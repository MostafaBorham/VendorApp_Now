// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/models/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/mappers/vendor_order_view_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';

import 'orders_tab_state.dart';

abstract class PollingOrdersController extends ChangeNotifier
    with WidgetsBindingObserver {
  PollingOrdersController({
    required Duration pollInterval,
    required String actionErrorMessage,
    required String networkActionErrorMessage,
    required ValueChanged<String> onMessage,
  }) : _pollInterval = pollInterval,
       _actionErrorMessage = actionErrorMessage,
       _networkActionErrorMessage = networkActionErrorMessage,
       _onMessage = onMessage;

  final Duration _pollInterval;
  final ValueChanged<String> _onMessage;

  OrdersTabState _state = OrdersTabState.initial();
  OrdersTabState get state => _state;

  Timer? _pollTimer;
  bool _isInitialized = false;
  bool _isDisposed = false;
  bool _isActive = true;
  int _fetchGeneration = 0;
  String _actionErrorMessage;
  String _networkActionErrorMessage;

  @protected
  Future<AppResult<List<VendorOrder>>> fetchOrders();

  @protected
  void onOrdersChanged(List<OrderModel> orders) {}

  @protected
  void onRemovedOrders(Iterable<String> orderUuids) {}

  void initialize({required bool isActive}) {
    if (_isInitialized) {
      setActive(isActive);
      return;
    }

    _isInitialized = true;
    _isActive = isActive;
    WidgetsBinding.instance.addObserver(this);
    unawaited(loadOrders());
    if (_isActive) {
      _startPolling();
    }
  }

  void setActive(bool isActive) {
    if (_isActive == isActive) {
      return;
    }

    _isActive = isActive;
    if (_isActive) {
      _startPolling();
      unawaited(pollForUpdates());
    } else {
      _stopPolling();
    }
  }

  void updateMessages({
    required String actionErrorMessage,
    required String networkActionErrorMessage,
  }) {
    _actionErrorMessage = actionErrorMessage;
    _networkActionErrorMessage = networkActionErrorMessage;
  }

  bool isProcessing(OrderModel order) {
    return _state.processingOrderUuids.contains(order.uuid);
  }

  Future<void> loadOrders() async {
    final generation = ++_fetchGeneration;
    _emit(
      _state.copyWith(isLoading: true, hasError: false, isNetworkError: false),
    );

    final result = await fetchOrdersSafely();
    if (_shouldIgnore(generation)) {
      return;
    }

    final orders = result.dataOrNull;
    final failure = result.failureOrNull;
    if (orders == null) {
      _emit(
        _state.copyWith(
          isLoading: false,
          hasError: true,
          isNetworkError: failure?.isNetworkFailure ?? false,
        ),
      );
      return;
    }

    _replaceOrders(
      orders.map(VendorOrderViewMapper.toOrderModel).toList(growable: false),
    );
  }

  Future<void> pollForUpdates() async {
    if (_isDisposed || _state.isLoading) {
      return;
    }

    final generation = ++_fetchGeneration;
    final result = await fetchOrdersSafely();
    if (_shouldIgnore(generation)) {
      return;
    }

    final orders = result.dataOrNull;
    if (orders == null || result.failureOrNull != null) {
      return;
    }

    final fresh = orders
        .map(VendorOrderViewMapper.toOrderModel)
        .toList(growable: false);
    final freshByUuid = {for (final order in fresh) order.uuid: order};
    final currentOrders = _state.orders;
    final processingUuids = _state.processingOrderUuids;

    final keptOrders = currentOrders
        .where(
          (order) =>
              freshByUuid.containsKey(order.uuid) ||
              processingUuids.contains(order.uuid),
        )
        .toList(growable: true);
    final knownUuids = keptOrders.map((order) => order.uuid).toSet();

    for (final order in fresh) {
      if (!knownUuids.contains(order.uuid)) {
        keptOrders.add(order);
      }
    }

    _replaceOrders(keptOrders);
  }

  Future<AppResult<List<VendorOrder>>> fetchOrdersSafely() async {
    try {
      return await fetchOrders();
    } catch (error) {
      return AppFailureResult<List<VendorOrder>>(mapToAppFailure(error));
    }
  }

  @protected
  bool beginProcessing(String uuid) {
    if (_state.processingOrderUuids.contains(uuid)) {
      return false;
    }

    _emit(
      _state.copyWith(
        processingOrderUuids: Set<String>.unmodifiable({
          ..._state.processingOrderUuids,
          uuid,
        }),
      ),
    );
    return true;
  }

  @protected
  void endProcessing(String uuid) {
    if (!_state.processingOrderUuids.contains(uuid)) {
      return;
    }

    final next = {..._state.processingOrderUuids}..remove(uuid);
    _emit(
      _state.copyWith(processingOrderUuids: Set<String>.unmodifiable(next)),
    );
  }

  @protected
  void removeOrder(String uuid) {
    final nextOrders = _state.orders
        .where((order) => order.uuid != uuid)
        .toList(growable: false);
    final nextProcessing = {..._state.processingOrderUuids}..remove(uuid);
    _emit(
      _state.copyWith(
        orders: List<OrderModel>.unmodifiable(nextOrders),
        processingOrderUuids: Set<String>.unmodifiable(nextProcessing),
      ),
      ordersChanged: true,
    );
  }

  @protected
  void updateOrderStatus(String uuid, String status) {
    final nextOrders = _state.orders
        .map(
          (order) =>
              order.uuid == uuid ? order.copyWith(status: status) : order,
        )
        .toList(growable: false);
    final nextProcessing = {..._state.processingOrderUuids}..remove(uuid);
    _emit(
      _state.copyWith(
        orders: List<OrderModel>.unmodifiable(nextOrders),
        processingOrderUuids: Set<String>.unmodifiable(nextProcessing),
      ),
      ordersChanged: true,
    );
  }

  @protected
  void showActionError(Object error) {
    _onMessage(
      _isNetworkFailure(error)
          ? _networkActionErrorMessage
          : _actionErrorMessage,
    );
  }

  void _replaceOrders(List<OrderModel> orders) {
    _emit(
      _state.copyWith(
        orders: List<OrderModel>.unmodifiable(orders),
        isLoading: false,
        hasError: false,
        isNetworkError: false,
      ),
      ordersChanged: true,
    );
  }

  bool _shouldIgnore(int generation) {
    return _isDisposed || generation != _fetchGeneration;
  }

  bool _isNetworkFailure(Object error) {
    return (error is VendorOrdersException && error.isNetworkFailure) ||
        (error is AppFailure && error.isNetworkFailure);
  }

  void _emit(OrdersTabState nextState, {bool ordersChanged = false}) {
    if (_isDisposed) {
      return;
    }

    final previousOrders = _state.orders;
    _state = nextState;
    notifyListeners();

    if (!ordersChanged) {
      return;
    }

    final previousUuids = previousOrders.map((order) => order.uuid).toSet();
    final nextUuids = nextState.orders.map((order) => order.uuid).toSet();
    final removedUuids = previousUuids.difference(nextUuids);
    if (removedUuids.isNotEmpty) {
      onRemovedOrders(removedUuids);
    }
    onOrdersChanged(nextState.orders);
  }

  void _startPolling() {
    if (!_isActive || _isDisposed) {
      return;
    }

    _pollTimer ??= Timer.periodic(_pollInterval, (_) => pollForUpdates());
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (_isActive) {
          _startPolling();
          unawaited(pollForUpdates());
        }
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _stopPolling();
        break;
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  void dispose() {
    if (_isDisposed) {
      return;
    }

    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    super.dispose();
  }
}
