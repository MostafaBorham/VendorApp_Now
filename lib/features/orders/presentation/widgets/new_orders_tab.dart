import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'new_order_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';
import 'request_denied_sheet.dart';

/// Tab: the list of new orders awaiting confirmation.
///
/// Approving or rejecting an order drops it from the list. Promoting it into
/// the "In Preparation" tab belongs in the data layer, so it is left out here.
class NewOrdersTab extends StatefulWidget {
  const NewOrdersTab({super.key});

  @override
  State<NewOrdersTab> createState() => _NewOrdersTabState();
}

class _NewOrdersTabState extends State<NewOrdersTab>
    with AutomaticKeepAliveClientMixin {
  final List<OrderModel> _orders = List.of(sampleNewOrders);

  void _remove(OrderModel order) => setState(() => _orders.remove(order));

  /// Opens the order-details screen and removes the order once the vendor
  /// approves or rejects it there.
  Future<void> _openDetails(OrderModel order) async {
    final decision = await Navigator.of(context).push<OrderDecision>(
      MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
    );
    if (!mounted || decision == null) return;
  }

  /// Prompts for a denial reason; removes the order only when the vendor
  /// confirms with "Denial".
  Future<void> _confirmReject(OrderModel order) async {
    final reason = await showRequestDeniedSheet(context);
    if (!mounted || reason == null) return;
    _remove(order);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_orders.isEmpty) {
      return EmptyTab(message: context.translate.ordersEmptyNew);
    }
    return OrdersList(
      itemCount: _orders.length,
      itemBuilder: (context, index) {
        final order = _orders[index];
        return NewOrderCard(
          order: order,
          onApprove: () {},
          onReject: () => _confirmReject(order),
          onDetails: () => _openDetails(order),
        );
      },
    );
  }
}
