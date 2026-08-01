import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../extentions.dart';
import '../theme/app_colors.dart';
import 'common_text.dart';

/// Centred title / message / retry layout shown in place of async content that
/// failed to load or came back empty. [title] and [onRetry] are optional so the
/// same widget covers "message only", "message + retry", and the full
/// "title + message + retry" variants that features previously re-implemented.
class AsyncContentMessageState extends StatelessWidget {
  const AsyncContentMessageState({
    super.key,
    this.title,
    required this.message,
    this.onRetry,
    this.retryLabel,
  });

  final String? title;
  final String message;
  final VoidCallback? onRetry;

  /// Overrides the retry button's label (defaults to the shared "retry"
  /// string) — e.g. FAQ's "contact support" call-to-action.
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              CommonText(
                title!,
                fontSize: 20,
                weight: FontWeight.w600,
                color: AppColors.neutral1200,
              ),
              const Gap(8),
            ],
            CommonText(
              message,
              fontSize: 15,
              weight: FontWeight.w500,
              color: AppColors.neutral600,
              alignment: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const Gap(12),
              TextButton(
                onPressed: onRetry,
                child: CommonText(
                  retryLabel ?? context.translate.retryButtonLabel,
                  fontSize: 16,
                  weight: FontWeight.w600,
                  color: AppColors.primary500Main,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AsyncContentLoading extends StatelessWidget {
  const AsyncContentLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
