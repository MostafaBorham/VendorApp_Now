// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/features/orders/application/orders_queries.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/models/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';

import 'polling_orders_controller.dart';

class InPreparationOrdersController extends PollingOrdersController {
  InPreparationOrdersController({
    required FetchInProgressOrdersUseCase fetchInProgressOrders,
    required MarkOrderReadyUseCase markOrderReady,
    required super.actionErrorMessage,
    required super.networkActionErrorMessage,
    required super.onMessage,
    this.onCountChanged,
  }) : _fetchInProgressOrders = fetchInProgressOrders,
       _markOrderReady = markOrderReady,
       super(pollInterval: _pollInterval);

  static const Duration _pollInterval = Duration(seconds: 20);

  final FetchInProgressOrdersUseCase _fetchInProgressOrders;
  final MarkOrderReadyUseCase _markOrderReady;
  final ValueChanged<int>? onCountChanged;

  @override
  Future<AppResult<List<VendorOrder>>> fetchOrders() {
    return _fetchInProgressOrders();
  }

  Future<void> markReady(OrderModel order) async {
    if (!beginProcessing(order.uuid)) {
      return;
    }

    try {
      final result = await _markOrderReady(
        UpdateOrderStatusCommand(orderId: OrderId.parse(order.uuid)),
      );
      final failure = result.failureOrNull;
      if (failure != null) {
        endProcessing(order.uuid);
        showActionError(failure);
        return;
      }

      updateOrderStatus(order.uuid, 'ready');
    } catch (error) {
      endProcessing(order.uuid);
      showActionError(error);
    }
  }

  @override
  void onOrdersChanged(List<OrderModel> orders) {
    onCountChanged?.call(orders.length);
  }
}
