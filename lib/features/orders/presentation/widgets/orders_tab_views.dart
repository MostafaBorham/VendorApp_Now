import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Shared vertically scrolling list of order cards with even spacing.
class OrdersList extends StatelessWidget {
  const OrdersList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const Gap(16),
      itemBuilder: itemBuilder,
    );
  }
}

/// Centred message shown when a tab has no orders.
class EmptyTab extends StatelessWidget {
  const EmptyTab({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CommonText(
        message,
        fontSize: 16,
        weight: FontWeight.w500,
        color: AppColors.neutral500,
        alignment: TextAlign.center,
      ),
    );
  }
}
