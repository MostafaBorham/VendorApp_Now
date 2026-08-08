import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';

import '../screens/order_details_screen.dart';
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
    bool showItemAvailability = false,
    bool readOnly = false,
  }) {
    return navigator.pushPage<OrderDecision>(
      context,
      (_) => OrderDetailsScreen(
        order: order,
        inPreparation: inPreparation,
        waitingForCourier: waitingForCourier,
        showItemAvailability: showItemAvailability,
        readOnly: readOnly,
      ),
    );
  }

  Future<String?> requestRejectReason(BuildContext context) {
    return showRequestDeniedSheet(context);
  }

  Future<void> openNotifications(BuildContext context) {
    return navigator.pushNamed<void>(context, AppRoutes.notificationsScreen);
  }
}
