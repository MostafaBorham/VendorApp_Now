import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

import 'order_card.dart';
import 'order_countdown.dart';
import 'order_details_button.dart';
import 'order_info_section.dart';
import 'order_model.dart';
import 'reject_button.dart';

/// Section: a new-order card.
///
/// Leads with the confirmation countdown, then the shared order info and
/// details button, and closes with the Approve / Reject actions.
class NewOrderCard extends StatelessWidget {
  const NewOrderCard({
    super.key,
    required this.order,
    this.onApprove,
    this.onReject,
    this.onDetails,
    this.onExpired,
    this.isProcessing = false,
  });

  final OrderModel order;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onDetails;

  /// Fired once the order's response countdown reaches zero. See
  /// [OrderCountdown.onExpired].
  final VoidCallback? onExpired;

  /// True while this order's approve/reject request is in flight — disables
  /// both actions so a second tap can't fire an overlapping request for the
  /// same order.
  final bool isProcessing;

  @override
  Widget build(BuildContext context) {
    return OrderCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrderCountdown(
            duration: order.remaining,
            deadline: order.respondByAt,
            onExpired: onExpired,
          ),
          const Gap(16),
          const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
          const Gap(16),
          OrderInfoSection(order: order),
          const Gap(16),
          OrderDetailsButton(onTap: onDetails),
          const Gap(12),
          Row(
            children: [
              Expanded(
                child: PrimaryActionButton(
                  label: context.translate.orderApprove,
                  isEnabled: !isProcessing,
                  isLoading: isProcessing,
                  onPressed: onApprove ?? () {},
                  height: 54,
                  borderRadius: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(12),
              Expanded(
                child: RejectButton(
                  label: context.translate.orderReject,
                  onPressed: isProcessing ? null : onReject,
                  borderRadius: 8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
