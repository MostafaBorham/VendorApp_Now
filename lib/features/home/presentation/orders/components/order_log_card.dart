import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'order_card.dart';
import 'order_details_button.dart';
import 'order_info_section.dart';
import 'order_model.dart';

/// Section: an order-history (log) card.
///
/// The shared order info — flagged with a "Completed" badge — above the details
/// button. Completed orders carry no further actions.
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
          OrderInfoSection(order: order, trailing: const CompletedBadge()),
          const Gap(16),
          OrderDetailsButton(onTap: onDetails),
        ],
      ),
    );
  }
}
