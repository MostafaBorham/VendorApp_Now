import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../extentions.dart';
import '../theme/app_colors.dart';
import 'common_text.dart';

/// Shared centred title/message/retry layout for a screen's load-error and
/// empty-content states — previously duplicated near-verbatim between
/// `LegalDocumentScreen`'s `_LegalMessageState` and `FaqScreen`'s
/// `_FaqMessageState`.
class AsyncContentMessageState extends StatelessWidget {
  const AsyncContentMessageState({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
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
              title,
              fontSize: 20,
              weight: FontWeight.w600,
              color: AppColors.neutral1200,
            ),
            const Gap(8),
            CommonText(
              message,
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

/// Centred spinner for the loading branch of an `AsyncValue.when` — shared
/// between `FaqScreen` and `LegalDocumentScreen`, which both show the exact
/// same indicator while [legalContentProvider] resolves.
class AsyncContentLoading extends StatelessWidget {
  const AsyncContentLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
