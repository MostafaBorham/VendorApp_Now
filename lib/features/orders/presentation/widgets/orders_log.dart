import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

import 'order_log_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

/// Tab: the read-only history of completed orders.
class OrdersLogTab extends StatelessWidget {
  const OrdersLogTab({super.key});

  @override
  Widget build(BuildContext context) {
    if (sampleNewOrders.isEmpty) {
      return EmptyTab(message: context.translate.ordersEmptyLog);
    }
    return OrdersList(
      itemCount: sampleNewOrders.length,
      itemBuilder: (context, index) =>
          OrderLogCard(order: sampleNewOrders[index]),
    );
  }
}
