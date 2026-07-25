import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/models/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'new_order_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';
import 'request_denied_sheet.dart';

/// Tab: the list of new orders awaiting confirmation.
///
/// Fetches the vendor's pending orders from the backend. Approving or
/// rejecting an order calls the corresponding backend action and drops it
/// from the list on success; promoting it into the "In Preparation" tab
/// belongs in that tab's own fetch, so it is left out here.
///
/// There is no push/WebSocket channel telling this app when a new order
/// arrives, and the backend's vendor response deadline can be as short as a
/// few tens of seconds — relying on the vendor to notice and pull-to-refresh
/// is not good enough. Until a real push channel exists, this tab polls in
/// the background at [_pollInterval] for as long as it stays mounted (which,
/// via [AutomaticKeepAliveClientMixin] under the tab bar's [TabBarView], is
/// the whole time the store stays open — see [OrdersTabs]).
class NewOrdersTab extends StatefulWidget {
  const NewOrdersTab({super.key, this.repository});

  /// Test-only injection seam.
  final VendorOrdersRepository? repository;

  @override
  State<NewOrdersTab> createState() => _NewOrdersTabState();
}

class _NewOrdersTabState extends State<NewOrdersTab>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  late final VendorOrdersRepository _repository =
      widget.repository ?? VendorOrdersRepository();

  /// Stopgap for the lack of a push/WebSocket channel — see the class doc.
  static const Duration _pollInterval = Duration(seconds: 20);
  Timer? _pollTimer;

  List<OrderModel> _orders = [];
  bool _isLoading = true;
  bool _hasError = false;
  bool _isNetworkError = false;
  bool _didFetchInitialOrders = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didFetchInitialOrders) {
      _didFetchInitialOrders = true;
      WidgetsBinding.instance.addObserver(this);
      _loadOrders();
      _startPolling();
    }
  }

  void _startPolling() {
    _pollTimer ??= Timer.periodic(_pollInterval, (_) => _pollForNewOrders());
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// Stops polling while the app is backgrounded — there is no point
  /// re-fetching the whole pending-orders list every 20 seconds when the
  /// vendor cannot even see it, and a suspended app may not get to run the
  /// timer at all anyway. Resuming restarts the timer and immediately
  /// catches up rather than waiting up to a full [_pollInterval] to notice
  /// what changed while away — [_pollForNewOrders] already merges quietly
  /// without disturbing any card still on screen, so firing it right away is
  /// safe.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _startPolling();
        unawaited(_pollForNewOrders());
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _stopPolling();
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    for (final timer in _expiryChecks.values) {
      timer.cancel();
    }
    if (widget.repository == null) {
      _repository.dispose();
    }
    super.dispose();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final orders = await _repository.fetchPendingOrders();

      if (!mounted) return;
      setState(() {
        _orders = orders.map(VendorOrderMapper.toOrderModel).toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isNetworkError = e is VendorOrdersException && e.isNetworkFailure;
        _isLoading = false;
      });
    }
  }

  /// Background refresh driven by [_pollTimer]: silently merges freshly
  /// fetched pending orders into [_orders] — appending ones that just
  /// arrived and dropping ones that left `pending` elsewhere (accepted or
  /// expired) — without disturbing any card still present (so a ticking
  /// [OrderCountdown] or an in-flight approve/reject is never reset or
  /// interrupted) and without flashing the full-screen loading/error state
  /// a foreground pull-to-refresh would.
  Future<void> _pollForNewOrders() async {
    if (!mounted || _isLoading) return;

    List<VendorOrder> fresh;
    try {
      fresh = await _repository.fetchPendingOrders();
    } catch (_) {
      return; // Background refresh — stay quiet, the next tick retries.
    }

    if (!mounted) return;

    final freshByUuid = {for (final order in fresh) order.uuid: order};

    setState(() {
      _orders.removeWhere(
        (order) =>
            !freshByUuid.containsKey(order.uuid) &&
            !_processingOrderUuids.contains(order.uuid),
      );

      final knownUuids = _orders.map((order) => order.uuid).toSet();
      for (final entry in freshByUuid.entries) {
        if (!knownUuids.contains(entry.key)) {
          _orders.add(VendorOrderMapper.toOrderModel(entry.value));
        }
      }
    });
  }

  /// Orders with an approve/reject action currently in flight — guards
  /// against a double tap firing a second, overlapping request for the same
  /// order while the first hasn't resolved yet.
  final Set<String> _processingOrderUuids = {};

  bool _isProcessing(OrderModel order) => _processingOrderUuids.contains(order.uuid);

  void _remove(OrderModel order) => setState(() {
    _orders.remove(order);
    _processingOrderUuids.remove(order.uuid);
  });

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Distinguishes "you're offline" from a generic action failure so the
  /// vendor isn't told to "try again" for a problem retrying won't fix.
  void _showActionError(Object error) {
    final isNetwork = error is VendorOrdersException && error.isNetworkFailure;
    _showMessage(
      isNetwork
          ? context.translate.orderActionErrorMessageNetwork
          : context.translate.orderActionErrorMessage,
    );
  }

  Future<void> _approve(OrderModel order) async {
    if (_isProcessing(order)) return;
    setState(() => _processingOrderUuids.add(order.uuid));

    try {
      await _repository.acceptOrder(order.uuid);
      if (!mounted) return;
      _remove(order);
    } catch (e) {
      if (!mounted) return;
      setState(() => _processingOrderUuids.remove(order.uuid));
      _showActionError(e);
    }
  }

  /// Re-check interval and cap for [_handleExpired] — bounded so a card the
  /// vendor never acts on and never revisits doesn't poll forever. 8 tries at
  /// 15s covers ~2 minutes, comfortably past the `orders:expire-unresponded`
  /// scheduler's 1-minute cadence.
  static const Duration _expiryRecheckInterval = Duration(seconds: 15);
  static const int _maxExpiryRechecks = 8;

  /// One re-check timer per order currently past its response deadline.
  final Map<String, Timer> _expiryChecks = {};

  /// Called once an order's [OrderCountdown] reaches zero. The countdown
  /// going red doesn't itself mean anything changed server-side — the
  /// scheduled `orders:expire-unresponded` sweep is what actually rejects it,
  /// on its own cadence — so this silently re-checks the single order and
  /// drops its card the moment the backend confirms it left `pending`,
  /// instead of leaving a stale "still pending" card ticking up overtime
  /// until the vendor happens to pull-to-refresh.
  void _handleExpired(OrderModel order) {
    if (_expiryChecks.containsKey(order.uuid)) return;

    var attempts = 0;

    Future<void> check(Timer? timer) async {
      attempts++;
      final fresh = await _repository.fetchOrder(order.uuid);

      if (!mounted) {
        timer?.cancel();
        _expiryChecks.remove(order.uuid);
        return;
      }

      if (fresh != null && fresh.status != 'pending') {
        timer?.cancel();
        _expiryChecks.remove(order.uuid);
        setState(() => _orders.removeWhere((o) => o.uuid == order.uuid));
        return;
      }

      if (attempts >= _maxExpiryRechecks) {
        timer?.cancel();
        _expiryChecks.remove(order.uuid);
      }
    }

    unawaited(check(null));
    _expiryChecks[order.uuid] = Timer.periodic(_expiryRecheckInterval, check);
  }

  /// Opens the order-details screen and applies the same approve/reject
  /// handling the card's own buttons use, once the vendor acts there.
  Future<void> _openDetails(OrderModel order) async {
    final decision = await Navigator.of(context).push<OrderDecision>(
      MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
    );
    if (!mounted || decision == null) return;

    switch (decision) {
      case OrderDecision.approved:
        await _approve(order);
      case OrderDecision.rejected:
        await _confirmReject(order);
    }
  }

  /// Prompts for a denial reason; removes the order only when the vendor
  /// confirms with "Denial" and the backend accepts the rejection.
  ///
  /// The in-flight guard only spans the network call, not the time spent
  /// choosing a reason on the sheet — that wait can be arbitrarily long and
  /// the sheet's own modal barrier already prevents a second tap reaching
  /// the card underneath while it's open.
  Future<void> _confirmReject(OrderModel order) async {
    if (_isProcessing(order)) return;

    final reason = await showRequestDeniedSheet(context);
    if (!mounted || reason == null) return;
    if (_isProcessing(order)) return;
    setState(() => _processingOrderUuids.add(order.uuid));

    try {
      await _repository.rejectOrder(
        order.uuid,
        reason.isEmpty ? null : reason,
      );
      if (!mounted) return;
      _remove(order);
    } catch (e) {
      if (!mounted) return;
      setState(() => _processingOrderUuids.remove(order.uuid));
      _showActionError(e);
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading) {
      return const _NewOrdersSkeleton();
    }

    if (_hasError) {
      return OrderLoadErrorState(onRetry: _loadOrders, isNetworkError: _isNetworkError);
    }

    if (_orders.isEmpty) {
      return EmptyTab(message: context.translate.ordersEmptyNew);
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: OrdersList(
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          return NewOrderCard(
            key: ValueKey(order.uuid),
            order: order,
            onApprove: () => _approve(order),
            onReject: () => _confirmReject(order),
            onDetails: () => _openDetails(order),
            onExpired: () => _handleExpired(order),
            isProcessing: _isProcessing(order),
          );
        },
      ),
    );
  }
}

/// Shown while the pending-orders first fetch is in flight — the real
/// [NewOrderCard] filled with placeholder content and shaded by
/// [Skeletonizer], rather than a generic spinner, so the loading screen
/// already previews the shape of what's coming.
class _NewOrdersSkeleton extends StatelessWidget {
  const _NewOrdersSkeleton();

  static const int _itemCount = 3;

  // Two placeholder orders, alternated, so the shaded bones aren't all
  // identically sized — closer to how real orders actually vary.
  static final List<OrderModel> _placeholders = [
    OrderModel(
      orderNumber: '#ORD-00000000',
      location: 'Sample delivery address for the loading skeleton',
      total: 130,
      remaining: const Duration(seconds: 30),
    ),
    OrderModel(
      orderNumber: '#ORD-0000',
      location: 'Shorter address',
      total: 45,
      remaining: const Duration(seconds: 30),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: OrdersList(
        itemCount: _itemCount,
        itemBuilder: (context, index) => NewOrderCard(
          order: _placeholders[index % _placeholders.length],
          onApprove: () {},
          onReject: () {},
          onDetails: () {},
        ),
      ),
    );
  }
}
