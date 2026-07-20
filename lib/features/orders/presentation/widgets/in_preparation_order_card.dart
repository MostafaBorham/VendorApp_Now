import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

import 'order_card.dart';
import 'order_details_button.dart';
import 'order_info_section.dart';
import 'order_is_ready.dart';
import 'order_model.dart';

/// Section: an in-preparation (processing) order card.
///
/// The shared order info and details button, closed by a full-width
/// "Ready For Delivery" action.
class InPreparationOrderCard extends StatelessWidget {
  const InPreparationOrderCard({
    super.key,
    required this.order,
    this.onReadyForDelivery,
    this.onDetails,
    this.waitingForCourier = false,
    this.isProcessing = false,
  });

  final OrderModel order;
  final VoidCallback? onReadyForDelivery;
  final VoidCallback? onDetails;
  final bool waitingForCourier;

  /// True while this order's "mark ready" request is in flight — disables
  /// the action so a second tap can't fire an overlapping request.
  final bool isProcessing;

  @override
  Widget build(BuildContext context) {
    return OrderCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrderInfoSection(order: order),
          const Gap(16),
          OrderDetailsButton(onTap: onDetails),
          const Gap(12),
          if (waitingForCourier) OrderDetailsIsReadyNotify(),
          const Gap(12),
          PrimaryActionButton(
            label: waitingForCourier
                ? context.translate.orderWaitingCourier
                : context.translate.orderReadyForDelivery,
            isEnabled: !waitingForCourier && !isProcessing,
            isLoading: isProcessing,
            onPressed: onReadyForDelivery ?? () {},
            height: 54,
            borderRadius: 8,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }
}
