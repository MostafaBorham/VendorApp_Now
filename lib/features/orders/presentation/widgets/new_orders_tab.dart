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
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/models/vendor_order.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/mappers/vendor_order_view_mapper.dart';
import 'new_order_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';
import 'request_denied_sheet.dart';

class NewOrdersTab extends ConsumerStatefulWidget {
  const NewOrdersTab({super.key, this.repository, this.isActive = true});

  final VendorOrdersRepositoryContract? repository;

  final bool isActive;

  @override
  ConsumerState<NewOrdersTab> createState() => _NewOrdersTabState();
}

class _NewOrdersTabState extends ConsumerState<NewOrdersTab>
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
  void didUpdateWidget(NewOrdersTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive == oldWidget.isActive) return;

    if (widget.isActive) {
      _startPolling();
      unawaited(_pollForNewOrders());
    } else {
      _stopPolling();
    }
  }

  void _startPolling() {
    if (!widget.isActive) return;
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
    super.dispose();
  }

  int _fetchGeneration = 0;

  FetchPendingOrdersUseCase get _fetchPendingOrders {
    final repository = widget.repository;
    if (repository != null) {
      return FetchPendingOrdersUseCase(repository);
    }
    return ref.read(fetchPendingOrdersUseCaseProvider);
  }

  FetchOrderUseCase get _fetchOrder {
    final repository = widget.repository;
    if (repository != null) {
      return FetchOrderUseCase(repository);
    }
    return ref.read(fetchOrderUseCaseProvider);
  }

  AcceptOrderUseCase get _acceptOrder {
    final repository = widget.repository;
    if (repository != null) {
      return AcceptOrderUseCase(repository);
    }
    return ref.read(acceptOrderUseCaseProvider);
  }

  RejectOrderUseCase get _rejectOrder {
    final repository = widget.repository;
    if (repository != null) {
      return RejectOrderUseCase(repository);
    }
    return ref.read(rejectOrderUseCaseProvider);
  }

  Future<void> _loadOrders() async {
    final generation = ++_fetchGeneration;

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final result = await _fetchPendingOrders();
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

  Future<void> _pollForNewOrders() async {
    if (!mounted || _isLoading) return;
    final generation = ++_fetchGeneration;

    List<VendorOrder> fresh;
    try {
      final result = await _fetchPendingOrders();
      fresh = result.dataOrNull ?? const <VendorOrder>[];
      if (result.failureOrNull != null) {
        return;
      }
    } catch (_) {
      return; // Background refresh — stay quiet, the next tick retries.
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
  }

  final Set<String> _processingOrderUuids = {};

  bool _isProcessing(OrderModel order) =>
      _processingOrderUuids.contains(order.uuid);

  void _remove(OrderModel order) => setState(() {
    _orders.removeWhere((o) => o.uuid == order.uuid);
    _processingOrderUuids.remove(order.uuid);
    _expiryChecks.remove(order.uuid)?.cancel();
  });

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

  Future<void> _approve(OrderModel order) async {
    if (_isProcessing(order)) return;
    setState(() => _processingOrderUuids.add(order.uuid));

    try {
      final result = await _acceptOrder(
        UpdateOrderStatusCommand(orderId: OrderId.parse(order.uuid)),
      );
      final failure = result.failureOrNull;
      if (failure != null) {
        if (!mounted) return;
        _showActionError(failure);
        setState(() => _processingOrderUuids.remove(order.uuid));
        return;
      }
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
      final result = await _fetchOrder(
        FetchOrderQuery(orderId: OrderId.parse(order.uuid)),
      );
      final fresh = result.dataOrNull;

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

  final Set<String> _openingDetailsUuids = {};

  Future<void> _openDetails(OrderModel order) async {
    if (!_openingDetailsUuids.add(order.uuid)) return;

    final OrderDecision? decision;
    try {
      decision = await Navigator.of(context).push<OrderDecision>(
        MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
      );
    } finally {
      _openingDetailsUuids.remove(order.uuid);
    }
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
      final result = await _rejectOrder(
        UpdateOrderStatusCommand(
          orderId: OrderId.parse(order.uuid),
          reason: reason.isEmpty ? null : reason,
        ),
      );
      final failure = result.failureOrNull;
      if (failure != null) {
        if (!mounted) return;
        _showActionError(failure);
        setState(() => _processingOrderUuids.remove(order.uuid));
        return;
      }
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
