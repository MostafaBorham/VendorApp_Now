import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_queries.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';

import 'polling_orders_controller.dart';

class NewOrdersController extends PollingOrdersController {
  NewOrdersController({
    required this._fetchPendingOrders,
    required this._fetchOrder,
    required this._acceptOrder,
    this.onCountChanged,
    required this._rejectOrder,
    required super.actionErrorMessage,
    required super.networkActionErrorMessage,
    required super.onMessage,
  }) : super(pollInterval: _pollInterval);

  static const Duration _pollInterval = Duration(seconds: 20);
  static const Duration _expiryRecheckInterval = Duration(seconds: 15);
  static const int _maxExpiryRechecks = 8;

  final FetchPendingOrdersUseCase _fetchPendingOrders;
  final FetchOrderUseCase _fetchOrder;
  final AcceptOrderUseCase _acceptOrder;
  final RejectOrderUseCase _rejectOrder;
  final Map<String, Timer> _expiryChecks = {};
  final ValueChanged<int>? onCountChanged;

  @override
  Future<AppResult<List<VendorOrder>>> fetchOrders() {
    return _fetchPendingOrders();
  }

  Future<void> approve(OrderModel order) async {
    if (!beginProcessing(order.uuid)) {
      return;
    }

    try {
      final result = await _acceptOrder(
        UpdateOrderStatusCommand(orderId: OrderId.parse(order.uuid)),
      );
      final failure = result.failureOrNull;
      if (failure != null) {
        endProcessing(order.uuid);
        showActionError(failure);
        return;
      }

      removeOrder(order.uuid);
    } catch (error) {
      endProcessing(order.uuid);
      showActionError(error);
    }
  }

  Future<void> reject(OrderModel order, String? reason) async {
    if (!beginProcessing(order.uuid)) {
      return;
    }

    try {
      final result = await _rejectOrder(
        UpdateOrderStatusCommand(
          orderId: OrderId.parse(order.uuid),
          reason: reason?.isEmpty == true ? null : reason,
        ),
      );
      final failure = result.failureOrNull;
      if (failure != null) {
        endProcessing(order.uuid);
        showActionError(failure);
        return;
      }

      removeOrder(order.uuid);
    } catch (error) {
      endProcessing(order.uuid);
      showActionError(error);
    }
  }

  void handleExpired(OrderModel order) {
    if (_expiryChecks.containsKey(order.uuid)) {
      return;
    }

    var attempts = 0;

    Future<void> check(Timer? timer) async {
      attempts++;
      final result = await _fetchOrder(
        FetchOrderQuery(orderId: OrderId.parse(order.uuid)),
      );
      final fresh = result.dataOrNull;

      if (fresh != null && fresh.status != 'pending') {
        timer?.cancel();
        _expiryChecks.remove(order.uuid);
        removeOrder(order.uuid);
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

  @override
  void onRemovedOrders(Iterable<String> orderUuids) {
    for (final uuid in orderUuids) {
      _expiryChecks.remove(uuid)?.cancel();
    }
  }

  @override
  void onOrdersChanged(List<OrderModel> orders) {
    onCountChanged?.call(orders.length);
  }

  @override
  void dispose() {
    for (final timer in _expiryChecks.values) {
      timer.cancel();
    }
    _expiryChecks.clear();
    super.dispose();
  }
}
