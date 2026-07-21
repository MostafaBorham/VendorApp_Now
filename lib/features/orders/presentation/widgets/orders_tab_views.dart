import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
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

/// Shared error state for a tab whose orders failed to load — a title, a
/// message and a retry button. Identical across all three order tabs, so it
/// lives here once instead of as a private copy in each.
class OrderLoadErrorState extends StatelessWidget {
  const OrderLoadErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CommonText(
            context.translate.ordersLoadErrorTitle,
            fontSize: 20,
            weight: FontWeight.w600,
            color: AppColors.neutral1200,
          ),
          const SizedBox(height: 8),
          CommonText(
            context.translate.ordersLoadErrorMessage,
            fontSize: 15,
            weight: FontWeight.w500,
            color: AppColors.neutral600,
            alignment: TextAlign.center,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRetry,
            child: CommonText(
              context.translate.retryButtonLabel,
              fontSize: 16,
              weight: FontWeight.w600,
              color: AppColors.primary500Main,
            ),
          ),
        ],
      ),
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
