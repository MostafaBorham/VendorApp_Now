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

  final Set<String> _processingOrderUuids = {};

  bool _isProcessing(OrderModel order) =>
      _processingOrderUuids.contains(order.uuid);

  void _remove(OrderModel order) => setState(() {
    _orders.remove(order);
    _processingOrderUuids.remove(order.uuid);
  });

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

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

  static const Duration _expiryRecheckInterval = Duration(seconds: 15);
  static const int _maxExpiryRechecks = 8;

  final Map<String, Timer> _expiryChecks = {};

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

  Future<void> _confirmReject(OrderModel order) async {
    if (_isProcessing(order)) return;

    final reason = await showRequestDeniedSheet(context);
    if (!mounted || reason == null) return;
    if (_isProcessing(order)) return;
    setState(() => _processingOrderUuids.add(order.uuid));

    try {
      await _repository.rejectOrder(order.uuid, reason.isEmpty ? null : reason);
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
      return OrderLoadErrorState(
        onRetry: _loadOrders,
        isNetworkError: _isNetworkError,
      );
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

class _NewOrdersSkeleton extends StatelessWidget {
  const _NewOrdersSkeleton();

  static const int _itemCount = 3;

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
