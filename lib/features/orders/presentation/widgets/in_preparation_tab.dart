import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'in_preparation_order_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

/// Tab: the list of orders being prepared.
///
/// Marking an order "Ready For Delivery" drops it from the list.
class InPreparationTab extends StatefulWidget {
  const InPreparationTab({super.key});

  @override
  State<InPreparationTab> createState() => _InPreparationTabState();
}

class _InPreparationTabState extends State<InPreparationTab>
    with AutomaticKeepAliveClientMixin {
  final List<OrderModel> _orders = List.of(sampleNewOrders);

  /// Opens the order-details screen and removes the order once the vendor
  /// approves or rejects it there.
  Future<void> _openDetails(
    OrderModel order, {
    bool isPrep = false,
    bool waitingForCourier = false,
  }) async {
    final decision = await Navigator.of(context).push<OrderDecision>(
      MaterialPageRoute(
        builder: (_) => OrderDetailsScreen(
          order: order,
          inPreparation: isPrep,
          waitingForCourier: waitingForCourier,
        ),
      ),
    );
    if (!mounted || decision == null) return;
  }

  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_orders.isEmpty) {
      return EmptyTab(message: context.translate.ordersEmptyInPreparation);
    }
    return OrdersList(
      itemCount: _orders.length,
      itemBuilder: (context, index) {
        final order = _orders[index];
        return InPreparationOrderCard(
          order: order,
          waitingForCourier: index == 1 ? true : false,
          onReadyForDelivery: () {},
          onDetails: () => _openDetails(
            order,
            isPrep: true,
            waitingForCourier: index == 1 ? true : false,
          ),
        );
      },
    );
  }
}
