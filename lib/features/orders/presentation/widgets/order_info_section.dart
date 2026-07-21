import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import 'order_model.dart';
import 'riyal_price.dart';

/// Shared block listing an order's number, location and total — common to all
/// three card states. An optional [trailing] widget (e.g. a status badge) is
/// placed at the end of the order-number row.
class OrderInfoSection extends StatelessWidget {
  const OrderInfoSection({super.key, required this.order, this.trailing});

  final OrderModel order;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _DetailLine(
                label: context.translate.orderNumberLabel,
                value: order.orderNumber,
              ),
            ),
            ?trailing,
          ],
        ),
        const Gap(12),
        _DetailLine(
          label: context.translate.orderLocationLabel,
          value: order.location,
        ),
        const Gap(12),
        Row(
          children: [
            CommonText(
              context.translate.orderTotalLabel,
              fontSize: 16,
              weight: FontWeight.w500,
              color: AppColors.neutral500,
            ),
            const Spacer(),
            RiyalPrice(amount: order.total),
          ],
        ),
      ],
    );
  }
}

/// A `label: value` line where the label is muted and the value is emphasised.
class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.neutral500,
            ),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.neutral1200,
            ),
          ),
        ],
      ),
    );
  }
}

/// Status pill shown on an order-history card: green "Completed" for a
/// delivered/on_the_way order, red "Rejected"/"Cancelled" for the dead-end
/// outcomes — a rejected or customer-cancelled order is not a success and
/// must not be badged the same as one that actually reached the customer.
class OrderHistoryBadge extends StatelessWidget {
  const OrderHistoryBadge({super.key, required this.status});

  /// The backend's raw order status (see [OrderModel.status]).
  final String status;

  bool get _isDeadEnd => status == 'rejected' || status == 'cancelled';

  @override
  Widget build(BuildContext context) {
    final Color dotColor = _isDeadEnd ? AppColors.error : AppColors.primaryGreen;
    final Color background = _isDeadEnd
        ? AppColors.errorLight
        : AppColors.surfaceGreenLight;
    final String label = switch (status) {
      'rejected' => context.translate.orderStatusRejected,
      'cancelled' => context.translate.orderStatusCancelled,
      _ => context.translate.orderStatusCompleted,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const Gap(6),
          CommonText(
            label,
            fontSize: 13,
            weight: FontWeight.w600,
            color: dotColor,
          ),
        ],
      ),
    );
  }
}
