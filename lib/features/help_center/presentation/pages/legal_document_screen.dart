import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../data/models/legal_document_content.dart';
import '../../domain/exceptions/legal_content_exception.dart';
import '../providers/legal_content_provider.dart';

/// Owns the scroll controller so the always-visible green scrollbar works
/// without a [StatefulWidget]; disposed automatically with the screen.
final _legalScrollControllerProvider = Provider.autoDispose<ScrollController>((
  ref,
) {
  final controller = ScrollController();
  ref.onDispose(controller.dispose);
  return controller;
});

/// One screen reused for both Privacy Policy and Terms & Conditions — only
/// [title] and [kind] differ. Content is fetched live from the backend's
/// Application Information module (see [legalContentProvider]) rather than
/// baked into the app, so an admin editing it there is reflected here
/// without a release.
class LegalDocumentScreen extends ConsumerWidget {
  const LegalDocumentScreen({
    super.key,
    required this.title,
    required this.kind,
  });

  final String title;
  final LegalDocumentKind kind;

  /// Splits fetched content into paragraphs and re-fetches on invalidation —
  /// shared between the initial load and pull-to-refresh so both apply the
  /// exact same success/empty logic.
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(legalContentProvider);
    // Wait for the new fetch so the RefreshIndicator's spinner stays up
    // until it actually resolves, rather than dismissing immediately. A
    // failure here just means the error state below takes over on
    // rebuild — nothing further to do with it here.
    try {
      await ref.read(legalContentProvider.future);
    } catch (_) {
      // Handled by the AsyncValue.error branch in build().
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(_legalScrollControllerProvider);
    final contentAsync = ref.watch(legalContentProvider);

    return Scaffold(
      appBar: CommonAppBarWithBackButton(title: title),
      backgroundColor: AppColors.white,
      body: contentAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final isServerFailure = error is LegalContentException && error.isServerFailure;
          return _LegalMessageState(
            title: context.translate.legalContentLoadErrorTitle,
            message: isServerFailure
                ? context.translate.legalContentServerErrorMessage
                : context.translate.legalContentLoadErrorMessage,
            onRetry: () => ref.invalidate(legalContentProvider),
          );
        },
        data: (content) {
          final locale = Localizations.localeOf(context);
          final text = kind.select(content).forLocale(locale);
          final paragraphs = text
              .split(RegExp(r'\n\s*\n'))
              .map((p) => p.trim())
              .where((p) => p.isNotEmpty)
              .toList();

          if (paragraphs.isEmpty) {
            return _LegalMessageState(
              title: context.translate.legalContentEmptyTitle,
              message: context.translate.legalContentEmptyMessage,
              onRetry: () => ref.invalidate(legalContentProvider),
            );
          }

          return RefreshIndicator(
            color: AppColors.primary500Main,
            onRefresh: () => _refresh(ref),
            child: RawScrollbar(
              controller: controller,
              thumbVisibility: true,
              thumbColor: AppColors.primary500Main,
              thickness: 5,
              radius: const Radius.circular(10),
              child: SingleChildScrollView(
                controller: controller,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < paragraphs.length; i++) ...[
                      CommonText(
                        paragraphs[i],
                        fontSize: 14,
                        weight: FontWeight.w400,
                        color: AppColors.neutral500,
                      ),
                      if (i != paragraphs.length - 1) const Gap(16),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Shared centred title/message/retry layout for both the load-error and
/// empty-content states — same shape, different copy.
class _LegalMessageState extends StatelessWidget {
  const _LegalMessageState({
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
