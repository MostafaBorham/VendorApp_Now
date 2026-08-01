import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

class OrdersList extends StatelessWidget {
  const OrdersList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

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

class OrderLoadErrorState extends StatelessWidget {
  const OrderLoadErrorState({
    super.key,
    required this.onRetry,
    this.isNetworkError = false,
  });

  final VoidCallback onRetry;

  final bool isNetworkError;

  @override
  Widget build(BuildContext context) {
    return AsyncContentMessageState(
      title: context.translate.ordersLoadErrorTitle,
      message: isNetworkError
          ? context.translate.ordersLoadErrorMessage
          : context.translate.orderActionErrorMessage,
      onRetry: onRetry,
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
