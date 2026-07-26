import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/features/orders/application/orders_providers.dart';
import 'package:nowdelivery_vendor_app/features/orders/application/orders_queries.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/contracts/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/models/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/mappers/vendor_order_view_mapper.dart';
import 'in_preparation_order_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

class InPreparationTab extends ConsumerStatefulWidget {
  const InPreparationTab({
    super.key,
    this.repository,
    this.onCountChanged,
    this.isActive = true,
  });

  final VendorOrdersRepositoryContract? repository;
  final ValueChanged<int>? onCountChanged;

  final bool isActive;

  @override
  ConsumerState<InPreparationTab> createState() => _InPreparationTabState();
}

class _InPreparationTabState extends ConsumerState<InPreparationTab>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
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
      if (widget.isActive) {
        _startPolling();
      }
    }
  }

  @override
  void didUpdateWidget(InPreparationTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive == oldWidget.isActive) return;

    if (widget.isActive) {
      _startPolling();
      unawaited(_pollForUpdates());
    } else {
      _stopPolling();
    }
  }

  void _startPolling() {
    if (!widget.isActive) return;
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
    super.dispose();
  }

  int _fetchGeneration = 0;

  FetchInProgressOrdersUseCase get _fetchInProgressOrders {
    final repository = widget.repository;
    if (repository != null) {
      return FetchInProgressOrdersUseCase(repository);
    }
    return ref.read(fetchInProgressOrdersUseCaseProvider);
  }

  MarkOrderReadyUseCase get _markOrderReadyUseCase {
    final repository = widget.repository;
    if (repository != null) {
      return MarkOrderReadyUseCase(repository);
    }
    return ref.read(markOrderReadyUseCaseProvider);
  }

  Future<void> _loadOrders() async {
    final generation = ++_fetchGeneration;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final result = await _fetchInProgressOrders();
      final orders = result.dataOrNull;
      final failure = result.failureOrNull;
      if (orders == null) {
        if (!mounted || generation != _fetchGeneration) return;
        setState(() {
          _hasError = true;
          _isNetworkError = failure?.isNetworkFailure ?? false;
          _isLoading = false;
        });
        return;
      }

      if (!mounted || generation != _fetchGeneration) return;
      setState(() {
        _orders = orders.map(VendorOrderViewMapper.toOrderModel).toList();
        _isLoading = false;
      });
      widget.onCountChanged?.call(_orders.length);
    } catch (e) {
      if (!mounted || generation != _fetchGeneration) return;
      setState(() {
        _hasError = true;
        _isNetworkError =
            (e is VendorOrdersException && e.isNetworkFailure) ||
            (e is AppFailure && e.isNetworkFailure);
        _isLoading = false;
      });
    }
  }

  Future<void> _pollForUpdates() async {
    if (!mounted || _isLoading) return;
    final generation = ++_fetchGeneration;

    List<VendorOrder> fresh;
    try {
      final result = await _fetchInProgressOrders();
      fresh = result.dataOrNull ?? const <VendorOrder>[];
      if (result.failureOrNull != null) {
        return;
      }
    } catch (_) {
      return;
    }

    if (!mounted || generation != _fetchGeneration) return;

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
          _orders.add(VendorOrderViewMapper.toOrderModel(entry.value));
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
    final isNetwork =
        (error is VendorOrdersException && error.isNetworkFailure) ||
        (error is AppFailure && error.isNetworkFailure);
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
      final result = await _markOrderReadyUseCase(
        UpdateOrderStatusCommand(orderId: OrderId.parse(order.uuid)),
      );
      final failure = result.failureOrNull;
      if (failure != null) {
        if (!mounted) return;
        setState(() => _processingOrderUuids.remove(order.uuid));
        _showActionError(failure);
        return;
      }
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

  final Set<String> _openingDetailsUuids = {};

  Future<void> _openDetails(
    OrderModel order, {
    required bool waitingForCourier,
  }) async {
    if (!_openingDetailsUuids.add(order.uuid)) return;

    final OrderDecision? decision;
    try {
      decision = await Navigator.of(context).push<OrderDecision>(
        MaterialPageRoute(
          builder: (_) => OrderDetailsScreen(
            order: order,
            inPreparation: true,
            waitingForCourier: waitingForCourier,
          ),
        ),
      );
    } finally {
      _openingDetailsUuids.remove(order.uuid);
    }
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
