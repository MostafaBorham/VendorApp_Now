import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import 'order_card.dart';
import 'order_model.dart';
import 'riyal_price.dart';

/// Section: the "Order Summary" cost breakdown card on the details screen.
///
/// Lists subtotal, delivery and VAT, then the emphasised grand total beneath a
/// divider.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key, required this.summary});

  final OrderSummary summary;

  @override
  Widget build(BuildContext context) {
    return OrderCard(
      child: Column(
        children: [
          _SummaryRow(
            label: context.translate.orderSummarySubtotal,
            amount: summary.subtotal,
          ),
          const Gap(16),
          _SummaryRow(
            label: context.translate.orderSummaryDelivery,
            amount: summary.delivery,
          ),
          const Gap(16),
          _SummaryRow(
            label: context.translate.orderSummaryVat,
            amount: summary.vat,
          ),
          const Gap(16),
          const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
          const Gap(16),
          _SummaryRow(
            label: context.translate.orderSummaryTotal,
            amount: summary.total,
            isTotal: true,
          ),
        ],
      ),
    );
  }
}

/// A single `label … amount` line; [isTotal] emphasises the grand total.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.amount,
    this.isTotal = false,
  });

  final String label;
  final double amount;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CommonText(
          label,
          fontSize: isTotal ? 18 : 16,
          weight: isTotal ? FontWeight.w500 : FontWeight.w400,
          color: AppColors.neutral1200,
        ),
        const Spacer(),
        RiyalPrice(
          amount: amount,
          amountFontSize: isTotal ? 20 : 16,
          symbolHeight: isTotal ? 20 : 16,
          weight: FontWeight.w500,
        ),
      ],
    );
  }
}
