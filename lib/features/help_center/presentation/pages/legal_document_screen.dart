import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:url_launcher/url_launcher.dart';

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
          final section = kind.select(content);
          final text = section.forLocale(locale);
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

          final updatedAt = section.updatedAt;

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
                    if (updatedAt != null) ...[
                      CommonText(
                        context.translate.legalContentLastUpdated(
                          DateFormat.yMMMMd(locale.toString()).format(updatedAt),
                        ),
                        fontSize: 12,
                        weight: FontWeight.w500,
                        color: AppColors.neutral400,
                      ),
                      const Gap(16),
                    ],
                    for (var i = 0; i < paragraphs.length; i++) ...[
                      _LegalParagraph(text: paragraphs[i]),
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

/// Renders one paragraph of legal document text:
///  - a leading "Label: " run-in heading, if the paragraph starts with one
///    (e.g. "Information We Collect: ..." — exactly how the actual seeded
///    Privacy Policy/Terms copy is written, in both Arabic and English), set
///    in bold rather than blending into the body text.
///  - any email address or URL found in the paragraph, as a tappable,
///    coloured, underlined span that opens the vendor's mail/browser app.
///
/// Both are derived purely from the plain text at render time — no
/// structured `{title, body}` content model or rich-text/HTML markup is
/// needed from the backend for either.
class _LegalParagraph extends StatefulWidget {
  const _LegalParagraph({required this.text});

  final String text;

  @override
  State<_LegalParagraph> createState() => _LegalParagraphState();
}

class _LegalParagraphState extends State<_LegalParagraph> {
  static const TextStyle _baseStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.neutral500,
  );
  static const TextStyle _headingStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.neutral1200,
  );
  static const TextStyle _linkStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.primary500Main,
    decoration: TextDecoration.underline,
    decorationColor: AppColors.primary500Main,
  );

  // A short run of non-colon text at the very start of the paragraph,
  // followed by a colon and at least one space — deliberately
  // script-agnostic (no A-Z assumption) so it matches an Arabic run-in
  // heading exactly as well as an English one. Capped at 80 characters so a
  // colon appearing naturally deep inside an ordinary sentence is never
  // mistaken for one.
  static final RegExp _headingPattern = RegExp(r'^([^:\n]{2,80}:)(\s+)');

  // A bare http(s) URL, or something shaped like an email address.
  static final RegExp _linkPattern = RegExp(
    r'(https?://[^\s]+)|([\w.+-]+@[\w-]+\.[\w.-]+)',
  );

  final List<TapGestureRecognizer> _recognizers = [];
  late List<InlineSpan> _spans;

  @override
  void initState() {
    super.initState();
    _spans = _buildSpans(widget.text);
  }

  @override
  void didUpdateWidget(covariant _LegalParagraph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _disposeRecognizers();
      _spans = _buildSpans(widget.text);
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  /// Built once per distinct [text] (not on every `build()`) so the
  /// [TapGestureRecognizer]s backing any link spans are stable for as long
  /// as the widget's identity is, rather than being torn down and recreated
  /// every frame.
  List<InlineSpan> _buildSpans(String text) {
    var body = text;
    final spans = <InlineSpan>[];

    final headingMatch = _headingPattern.matchAsPrefix(body);
    if (headingMatch != null) {
      spans.add(TextSpan(text: headingMatch.group(1), style: _headingStyle));
      spans.add(TextSpan(text: headingMatch.group(2), style: _baseStyle));
      body = body.substring(headingMatch.end);
    }

    var lastMatchEnd = 0;
    for (final match in _linkPattern.allMatches(body)) {
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(text: body.substring(lastMatchEnd, match.start), style: _baseStyle));
      }

      // A greedy URL/email match commonly swallows the sentence's own
      // trailing punctuation too (e.g. "visit https://example.com." or
      // "(see https://example.com)") — split that back out into plain text
      // rather than opening a corrupted link with a stray period/paren
      // stuck on the end of it.
      final rawMatch = match.group(0)!;
      final link = _stripTrailingPunctuation(rawMatch);
      final trailing = rawMatch.substring(link.length);

      final recognizer = TapGestureRecognizer()..onTap = () => _open(link);
      _recognizers.add(recognizer);
      spans.add(TextSpan(text: link, style: _linkStyle, recognizer: recognizer));
      if (trailing.isNotEmpty) {
        spans.add(TextSpan(text: trailing, style: _baseStyle));
      }

      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < body.length) {
      spans.add(TextSpan(text: body.substring(lastMatchEnd), style: _baseStyle));
    }

    return spans;
  }

  static const String _trailingPunctuation = ".,;:!?)]}'\"";

  static String _stripTrailingPunctuation(String match) {
    var end = match.length;
    while (end > 0 && _trailingPunctuation.contains(match[end - 1])) {
      end--;
    }
    return match.substring(0, end);
  }

  Future<void> _open(String link) async {
    final isEmail = !link.startsWith('http');
    final uri = isEmail ? Uri(scheme: 'mailto', path: link) : Uri.parse(link);

    // A failure here (no mail/browser app available, or a malformed URL
    // somehow slipping past the pattern above) isn't worth surfacing on a
    // screen that is otherwise just static reference text — the vendor
    // simply can't act on that one link this time.
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Ignored — see comment above.
    }
  }

  @override
  Widget build(BuildContext context) {
    return RichText(text: TextSpan(children: _spans));
  }
}
