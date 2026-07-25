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
    this.controller,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Lets a caller observe scroll position (e.g. the "Orders Log" tab
  /// triggering the next page as the list nears its end) — optional, since
  /// only a tab with more to page through needs one.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: controller,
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
  const OrderLoadErrorState({
    super.key,
    required this.onRetry,
    this.isNetworkError = false,
  });

  final VoidCallback onRetry;

  /// True when the load failed because the request never reached the
  /// backend at all (offline, DNS, timeout) — shows connectivity-specific
  /// copy instead of the generic fallback, mirroring how action failures
  /// (approve/reject/mark-ready) already distinguish the two elsewhere in
  /// these tabs.
  final bool isNetworkError;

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
            isNetworkError
                ? context.translate.ordersLoadErrorMessage
                : context.translate.orderActionErrorMessage,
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
