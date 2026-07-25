import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/models/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'in_preparation_order_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

/// Tab: the list of orders being prepared (accepted, preparing or already
/// marked ready) — waiting on a delivery man to pick them up.
///
/// Marking an order "Ready For Delivery" keeps it in this list (it's still
/// in progress until a driver picks it up) but flips its card into the
/// "waiting for courier" state.
///
/// Like [NewOrdersTab][], there is no push/WebSocket channel telling this app
/// when a driver picks an order up — this tab also polls in the background
/// (see [_pollInterval]) for as long as it stays mounted, which — via
/// [AutomaticKeepAliveClientMixin] under [OrdersTabs]'s [TabBarView] — is the
/// whole time the store stays open.
class InPreparationTab extends StatefulWidget {
  const InPreparationTab({super.key, this.repository, this.onCountChanged});

  /// Test-only injection seam.
  final VendorOrdersRepository? repository;

  /// Reports the fetched order count up to the tab bar's badge.
  final ValueChanged<int>? onCountChanged;

  @override
  State<InPreparationTab> createState() => _InPreparationTabState();
}

class _InPreparationTabState extends State<InPreparationTab>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  late final VendorOrdersRepository _repository =
      widget.repository ?? VendorOrdersRepository();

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
    _pollTimer ??= Timer.periodic(_pollInterval, (_) => _pollForUpdates());
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// See [NewOrdersTab]'s identical handling — stops polling while
  /// backgrounded and catches up immediately on resume instead of waiting up
  /// to a full [_pollInterval].
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _startPolling();
        unawaited(_pollForUpdates());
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
      final orders = await _repository.fetchInProgressOrders();

      if (!mounted) return;
      setState(() {
        _orders = orders.map(VendorOrderMapper.toOrderModel).toList();
        _isLoading = false;
      });
      widget.onCountChanged?.call(_orders.length);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isNetworkError = e is VendorOrdersException && e.isNetworkFailure;
        _isLoading = false;
      });
    }
  }

  /// Background refresh driven by [_pollTimer]: silently merges the freshly
  /// fetched in-progress list into [_orders] — appending an order newly
  /// accepted (e.g. from another device) and dropping one a driver has since
  /// picked up — without disturbing any card still present (so a "mark
  /// ready" in flight is never interrupted) or flashing the full-screen
  /// loading/error state a foreground pull-to-refresh would.
  Future<void> _pollForUpdates() async {
    if (!mounted || _isLoading) return;

    List<VendorOrder> fresh;
    try {
      fresh = await _repository.fetchInProgressOrders();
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

    widget.onCountChanged?.call(_orders.length);
  }

  /// Orders with a "mark ready" request currently in flight — guards against
  /// a double tap firing a second, overlapping request for the same order.
  final Set<String> _processingOrderUuids = {};

  bool _isProcessing(OrderModel order) => _processingOrderUuids.contains(order.uuid);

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

  /// The order stays in this tab once marked ready (it's still "in
  /// progress" until picked up), so only its local status is flipped to
  /// `ready` rather than removed or the whole list refetched from the
  /// network.
  Future<void> _markReady(OrderModel order) async {
    if (_isProcessing(order)) return;
    setState(() => _processingOrderUuids.add(order.uuid));

    try {
      await _repository.markReady(order.uuid);
      if (!mounted) return;
      setState(() {
        final index = _orders.indexWhere((o) => o.uuid == order.uuid);
        if (index != -1) {
          _orders[index] = _orders[index].copyWith(status: 'ready');
        }
        _processingOrderUuids.remove(order.uuid);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _processingOrderUuids.remove(order.uuid));
      _showActionError(e);
    }
  }

  /// Opens the order-details screen; in preparation mode it can only ever
  /// return [OrderDecision.approved] (its "Ready for Delivery" action).
  Future<void> _openDetails(OrderModel order, {required bool waitingForCourier}) async {
    final decision = await Navigator.of(context).push<OrderDecision>(
      MaterialPageRoute(
        builder: (_) => OrderDetailsScreen(
          order: order,
          inPreparation: true,
          waitingForCourier: waitingForCourier,
        ),
      ),
    );
    if (!mounted || decision != OrderDecision.approved) return;

    await _markReady(order);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading) {
      return const _InPreparationSkeleton();
    }

    if (_hasError) {
      return OrderLoadErrorState(onRetry: _loadOrders, isNetworkError: _isNetworkError);
    }

    if (_orders.isEmpty) {
      return EmptyTab(message: context.translate.ordersEmptyInPreparation);
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: OrdersList(
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          final waitingForCourier = order.status == 'ready';
          return InPreparationOrderCard(
            key: ValueKey(order.uuid),
            order: order,
            waitingForCourier: waitingForCourier,
            onReadyForDelivery: () => _markReady(order),
            onDetails: () => _openDetails(order, waitingForCourier: waitingForCourier),
            isProcessing: _isProcessing(order),
          );
        },
      ),
    );
  }
}

/// Shown while the in-progress-orders first fetch is in flight — the real
/// [InPreparationOrderCard] filled with placeholder content and shaded by
/// [Skeletonizer], rather than a generic spinner, so the loading screen
/// already previews the shape of what's coming.
class _InPreparationSkeleton extends StatelessWidget {
  const _InPreparationSkeleton();

  static const int _itemCount = 3;

  // Two placeholder orders, alternated, so the shaded bones aren't all
  // identically sized — closer to how real orders actually vary.
  static const List<OrderModel> _placeholders = [
    OrderModel(
      orderNumber: '#ORD-00000000',
      location: 'Sample delivery address for the loading skeleton',
      total: 130,
    ),
    OrderModel(orderNumber: '#ORD-0000', location: 'Shorter address', total: 45),
  ];

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: OrdersList(
        itemCount: _itemCount,
        itemBuilder: (context, index) => InPreparationOrderCard(
          order: _placeholders[index % _placeholders.length],
          onReadyForDelivery: () {},
          onDetails: () {},
        ),
      ),
    );
  }
}
