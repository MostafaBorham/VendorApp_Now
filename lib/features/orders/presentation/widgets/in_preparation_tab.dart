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

class InPreparationTab extends StatefulWidget {
  const InPreparationTab({super.key, this.repository, this.onCountChanged});

  final VendorOrdersRepository? repository;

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

  Future<void> _pollForUpdates() async {
    if (!mounted || _isLoading) return;

    List<VendorOrder> fresh;
    try {
      fresh = await _repository.fetchInProgressOrders();
    } catch (_) {
      return;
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

  final Set<String> _processingOrderUuids = {};

  bool _isProcessing(OrderModel order) =>
      _processingOrderUuids.contains(order.uuid);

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

  Future<void> _openDetails(
    OrderModel order, {
    required bool waitingForCourier,
  }) async {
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
      return OrderLoadErrorState(
        onRetry: _loadOrders,
        isNetworkError: _isNetworkError,
      );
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
            onDetails: () =>
                _openDetails(order, waitingForCourier: waitingForCourier),
            isProcessing: _isProcessing(order),
          );
        },
      ),
    );
  }
}

class _InPreparationSkeleton extends StatelessWidget {
  const _InPreparationSkeleton();

  static const int _itemCount = 3;

  static const List<OrderModel> _placeholders = [
    OrderModel(
      orderNumber: '#ORD-00000000',
      location: 'Sample delivery address for the loading skeleton',
      total: 130,
    ),
    OrderModel(
      orderNumber: '#ORD-0000',
      location: 'Shorter address',
      total: 45,
    ),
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
