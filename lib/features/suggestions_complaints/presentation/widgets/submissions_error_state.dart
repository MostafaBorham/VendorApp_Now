import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Shown in place of the submissions list when the first page fails to load.
class SubmissionsErrorState extends StatelessWidget {
  const SubmissionsErrorState({
    super.key,
    required this.isNetworkError,
    required this.onRetry,
  });

  final bool isNetworkError;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CommonText(
              context.translate.submissionsLoadErrorTitle,
              fontSize: 20,
              weight: FontWeight.w600,
              color: AppColors.neutral1200,
            ),
            const Gap(8),
            CommonText(
              isNetworkError
                  ? context.translate.suggestionsSubmitFailedNetwork
                  : context.translate.submissionsLoadErrorMessage,
              fontSize: 15,
              weight: FontWeight.w500,
              color: AppColors.neutral600,
              alignment: TextAlign.center,
            ),
            const Gap(12),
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
      ),
    );
  }
}
