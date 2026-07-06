import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

import 'order_is_ready.dart';
import 'reject_button.dart';

/// Fixed footer pairing the Approval and Rejection actions.
class ActionBar extends StatelessWidget {
  const ActionBar({
    super.key,
    required this.onApprove,
    required this.onReject,
    this.isPrepatation = false,
    this.waitingForCourier = false,
    this.onPrintInvoice,
  });

  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onPrintInvoice;
  final bool isPrepatation;
  final bool waitingForCourier;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.neutral100,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        child: isPrepatation
            ? Column(
                mainAxisSize: .min,
                spacing: 12,
                children: [
                  if (waitingForCourier) OrderDetailsIsReadyNotify(),
                  PrimaryActionButton(
                    label: waitingForCourier
                        ? context.translate.orderWaitingCourier
                        : context.translate.orderReadyForDeliveryAction,
                    isEnabled: !waitingForCourier,
                    onPressed: onApprove!,
                    height: 54,
                    borderRadius: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: PrimaryActionButton(
                      label: context.translate.orderApproval,
                      isEnabled: true,
                      onPressed: onApprove!,
                      height: 54,
                      borderRadius: 8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: RejectButton(
                      label: context.translate.orderRejection,
                      onPressed: onReject!,
                      borderRadius: 8,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
