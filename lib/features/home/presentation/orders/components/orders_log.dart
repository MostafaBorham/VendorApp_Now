import 'package:flutter/material.dart';

import 'order_log_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

/// Tab: the read-only history of completed orders.
class OrdersLogTab extends StatelessWidget {
  const OrdersLogTab({super.key});

  @override
  Widget build(BuildContext context) {
    if (sampleNewOrders.isEmpty) {
      return const EmptyTab(message: 'No orders logged yet.');
    }
    return OrdersList(
      itemCount: sampleNewOrders.length,
      itemBuilder: (context, index) =>
          OrderLogCard(order: sampleNewOrders[index]),
    );
  }
}
