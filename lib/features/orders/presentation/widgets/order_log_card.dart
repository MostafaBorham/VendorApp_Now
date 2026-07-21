import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'order_card.dart';
import 'order_details_button.dart';
import 'order_info_section.dart';
import 'order_model.dart';

/// Section: an order-history (log) card.
///
/// The shared order info — flagged with a status badge (Completed / Rejected
/// / Cancelled) — above the details button. History entries carry no further
/// actions regardless of which outcome they show.
class OrderLogCard extends StatelessWidget {
  const OrderLogCard({super.key, required this.order, this.onDetails});

  final OrderModel order;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context) {
    return OrderCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrderInfoSection(
            order: order,
            trailing: OrderHistoryBadge(status: order.status),
          ),
          const Gap(16),
          OrderDetailsButton(onTap: onDetails),
        ],
      ),
    );
  }
}
