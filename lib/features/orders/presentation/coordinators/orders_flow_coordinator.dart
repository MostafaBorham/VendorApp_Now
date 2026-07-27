import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';

import '../pages/order_details_screen.dart';
import '../widgets/order_model.dart';
import '../widgets/request_denied_sheet.dart';

class OrdersFlowCoordinator {
  const OrdersFlowCoordinator({required this.navigator});

  final AppNavigator navigator;

  Future<OrderDecision?> openOrderDetails(
    BuildContext context, {
    required OrderModel order,
    bool inPreparation = false,
    bool waitingForCourier = false,
  }) {
    return navigator.pushPage<OrderDecision>(
      context,
      (_) => OrderDetailsScreen(
        order: order,
        inPreparation: inPreparation,
        waitingForCourier: waitingForCourier,
      ),
    );
  }

  Future<String?> requestRejectReason(BuildContext context) {
    return showRequestDeniedSheet(context);
  }
}
