import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/network/poll_request_scope.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/lifecycle_polling_controller.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/request_tracking_change_notifier.dart';
import 'package:nowdelivery_vendor_app/core/presentation/messaging/failure_message_resolver.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/mappers/vendor_order_view_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';

import 'orders_tab_state.dart';

abstract class PollingOrdersController extends ChangeNotifier
    with RequestTrackingChangeNotifier {
  PollingOrdersController({
    required this.pollInterval,
    required this.actionErrorMessage,
    required this.networkActionErrorMessage,
    required this.onMessage,
  }) {
    _pollingController = LifecyclePollingController(
      pollInterval: pollInterval,
      onPoll: pollForUpdates,
    );
  }

  final Duration pollInterval;
  final ValueChanged<String> onMessage;
  late final LifecyclePollingController _pollingController;

  OrdersTabState _state = OrdersTabState.initial();
  OrdersTabState get state => _state;

  bool _isInitialized = false;
  bool _isActive = true;
  String actionErrorMessage;
  String networkActionErrorMessage;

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
    _pollingController.attach();
    unawaited(loadOrders());
    _pollingController.setActive(_isActive, pollNow: false);
  }

  void setActive(bool isActive) {
    if (_isActive == isActive) {
      return;
    }

    _isActive = isActive;
    _pollingController.setActive(_isActive);
  }

  void updateMessages({
    required String actionErrorMessage,
    required String networkActionErrorMessage,
  }) {
    this.actionErrorMessage = actionErrorMessage;
    this.networkActionErrorMessage = networkActionErrorMessage;
  }

  bool isProcessing(OrderModel order) {
    return _state.processingOrderUuids.contains(order.uuid);
  }

  Future<void> loadOrders() async {
    final generation = beginTrackedRequest();
    _emit(
      _state.copyWith(isLoading: true, hasError: false, isNetworkError: false),
    );

    final result = await fetchOrdersSafely();
    if (shouldIgnoreTrackedRequest(generation)) {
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
    if (isDisposed || _state.isLoading) {
      return;
    }

    final generation = beginTrackedRequest();
    // Runs inside the poll zone so LoggingHttpClient mutes this recurring
    // refresh; the initial load / manual refresh in loadOrders() is not wrapped
    // and stays logged.
    final result = await runAsPollRequest(fetchOrdersSafely);
    if (shouldIgnoreTrackedRequest(generation)) {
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
    onMessage(
      resolveFailureMessage(
        error,
        FailureMessageSet(
          genericMessage: actionErrorMessage,
          networkMessage: networkActionErrorMessage,
        ),
      ),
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

  void _emit(OrdersTabState nextState, {bool ordersChanged = false}) {
    if (isDisposed) {
      return;
    }

    final previousOrders = _state.orders;
    _state = nextState;
    notifyListenersIfActive();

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

  @override
  void dispose() {
    if (isDisposed) {
      return;
    }

    _pollingController.detach();
    super.dispose();
  }
}
