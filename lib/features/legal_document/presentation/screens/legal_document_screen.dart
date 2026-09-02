import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/models/localized_text_style.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:nowdelivery_vendor_app/features/application_information/domain/exceptions/application_information_exception.dart';
import 'package:nowdelivery_vendor_app/features/application_information/presentation/controllers/application_information_provider.dart';

import '../legal_document_kind.dart';

final _legalScrollControllerProvider = Provider.autoDispose<ScrollController>((
  ref,
) {
  final controller = ScrollController();
  ref.onDispose(controller.dispose);
  return controller;
});

class LegalDocumentScreen extends ConsumerWidget {
  const LegalDocumentScreen({
    super.key,
    required this.title,
    required this.kind,
  });

  final String title;
  final LegalDocumentKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(_legalScrollControllerProvider);
    final contentAsync = ref.watch(applicationInformationProvider);

    return Scaffold(
      appBar: CommonAppBarWithBackButton(title: title),
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: contentAsync.when(
          loading: () => const AsyncContentLoading(),
          error: (error, _) {
            return AsyncContentMessageState(
              title: context.translate.legalContentLoadErrorTitle,
              message: isApplicationInformationServerFailure(error)
                  ? context.translate.legalContentServerErrorMessage
                  : context.translate.legalContentLoadErrorMessage,
              onRetry: () => ref.invalidate(applicationInformationProvider),
            );
          },
          data: (content) {
            final locale = Localizations.localeOf(context);
            final section = kind.select(content);
            final text = section.forLocale(locale);
            final style = section.styleForLocale(locale);
        
            final paragraphs = text
                .split(RegExp(r'\n\s*\n'))
                .map((p) => p.trim())
                .where((p) => p.isNotEmpty)
                .toList();
        
            if (paragraphs.isEmpty) {
              return AsyncContentMessageState(
                title: context.translate.legalContentEmptyTitle,
                message: context.translate.legalContentEmptyMessage,
                onRetry: () => ref.invalidate(applicationInformationProvider),
              );
            }
        
            final updatedAt = section.updatedAt;
            final paragraphGap = style.paragraphSpacing ?? 16.0;
        
            return RefreshIndicator(
              color: AppColors.primary500Main,
              onRefresh: () => refreshApplicationInformation(ref),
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
                            DateFormat.yMMMMd(
                              locale.toString(),
                            ).format(updatedAt),
                          ),
                          fontSize: 12,
                          weight: FontWeight.w500,
                          color: AppColors.neutral400,
                        ),
                        Gap(paragraphGap),
                      ],
                      for (var i = 0; i < paragraphs.length; i++) ...[
                        _LegalParagraph(text: paragraphs[i], style: style),
                        if (i != paragraphs.length - 1) Gap(paragraphGap),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LegalParagraph extends StatefulWidget {
  const _LegalParagraph({required this.text, required this.style});

  final String text;
  final LocalizedTextStyle style;

  @override
  State<_LegalParagraph> createState() => _LegalParagraphState();
}

class _LegalParagraphState extends State<_LegalParagraph> {
  static final RegExp _headingPattern = RegExp(r'^([^:\n]{2,80}:)(\s+)');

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
    if (oldWidget.text != widget.text || oldWidget.style != widget.style) {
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

  TextStyle _baseStyle() {
    final fontSize = widget.style.fontSize ?? 14.0;
    final fontWeight = widget.style.fontWeight ?? FontWeight.w400;
    final letterSpacing = widget.style.letterSpacing;
    final lineHeight = widget.style.lineHeight;

    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: AppColors.neutral500,
      fontFamily: widget.style.fontFamily,
      letterSpacing: letterSpacing,
      height: lineHeight,
    );
  }

  TextStyle _headingStyle() {
    final fontSize = widget.style.fontSize ?? 14.0;
    final letterSpacing = widget.style.letterSpacing;
    final lineHeight = widget.style.lineHeight;
    final baseWeight = widget.style.fontWeight;
    final baseIndex = baseWeight != null
        ? FontWeight.values
              .indexOf(baseWeight)
              .clamp(0, FontWeight.values.length - 1)
        : 3;
    final boldIndex = (baseIndex + 3).clamp(0, FontWeight.values.length - 1);
    final fontWeight = FontWeight.values[boldIndex];

    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: AppColors.neutral1200,
      fontFamily: widget.style.fontFamily,
      letterSpacing: letterSpacing,
      height: lineHeight,
    );
  }

  TextStyle _linkStyle() {
    final fontSize = widget.style.fontSize ?? 14.0;
    final fontWeight = widget.style.fontWeight ?? FontWeight.w400;
    final letterSpacing = widget.style.letterSpacing;
    final lineHeight = widget.style.lineHeight;

    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: AppColors.primary500Main,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.primary500Main,
      fontFamily: widget.style.fontFamily,
      letterSpacing: letterSpacing,
      height: lineHeight,
    );
  }

  List<InlineSpan> _buildSpans(String text) {
    var body = text;
    final spans = <InlineSpan>[];

    final headingMatch = _headingPattern.matchAsPrefix(body);
    if (headingMatch != null) {
      spans.add(TextSpan(text: headingMatch.group(1), style: _headingStyle()));
      spans.add(TextSpan(text: headingMatch.group(2), style: _baseStyle()));
      body = body.substring(headingMatch.end);
    }

    spans.addAll(_tokenizeRichText(body));

    return spans;
  }

  /// Converts a Flutter-oriented plain text + inline delimiters payload
  /// (produced by the backend ApplicationInformationHtmlSanitizer bridge)
  /// into a list of [TextSpan] nodes with the correct styling applied.
  ///
  /// Delimiters recognised inside a single paragraph:
  ///   - `**text**` → bold
  ///   - `_text_`   → italic
  ///   - `__text__` → underline
  ///   - URLs / emails — recognised with a regex that mirrors the previous
  ///     `_linkPattern` and wrapped with the tappable [_linkStyle] and
  ///     `launchUrl` on-tap handler.
  ///
  /// Nesting is supported (for example `_italic **bold italic** end_`) by
  /// treating the 3 delimiters as a small state machine: each opening marker
  /// pushes a modifier onto an active stack and its matching closing marker
  /// pops it. The style at any point is the union of all modifiers currently
  /// on the stack, overlaid on top of [_baseStyle].
  ///
  /// A single scanning pass reads one run at a time (delimiter pair or link
  /// match) and flushes any intervening plain text with the current stack's
  /// merged style.
  List<InlineSpan> _tokenizeRichText(String source) {
    final spans = <InlineSpan>[];
    if (source.isEmpty) return spans;

    final activeMarkers = <String>[];
    var index = 0;
    final sb = StringBuffer();

    TextStyle currentStyle() {
      var style = _baseStyle();
      final weightStep = activeMarkers.contains('**') ? 3 : 0;
      if (weightStep > 0) {
        final baseIdx = FontWeight.values
            .indexOf(style.fontWeight ?? FontWeight.w400)
            .clamp(0, FontWeight.values.length - 1);
        final boldIdx = (baseIdx + weightStep).clamp(
          0,
          FontWeight.values.length - 1,
        );
        style = style.copyWith(fontWeight: FontWeight.values[boldIdx]);
      }
      if (activeMarkers.contains('_')) {
        style = style.copyWith(fontStyle: FontStyle.italic);
      }
      if (activeMarkers.contains('__')) {
        final existing = style.decoration ?? TextDecoration.none;
        final combined = TextDecoration.combine([
          existing,
          TextDecoration.underline,
        ]);
        style = style.copyWith(
          decoration: combined,
          decorationColor: style.color,
        );
      }
      return style;
    }

    void flushPlain() {
      if (sb.isEmpty) return;
      spans.add(TextSpan(text: sb.toString(), style: currentStyle()));
      sb.clear();
    }

    bool tryPushOrPopMarker(String marker) {
      if (activeMarkers.isNotEmpty && activeMarkers.last == marker) {
        activeMarkers.removeLast();
        return true;
      }
      // Prevent ambiguous underlined+italic start like `__text_` treated as
      // two separate markers — when an open and a close overlap, prefer the
      // longest existing stack match.
      if (marker == '_' &&
          activeMarkers.isNotEmpty &&
          activeMarkers.last == '__') {
        // fallthrough: still treat it as a push.
      }
      activeMarkers.add(marker);
      return true;
    }

    while (index < source.length) {
      final linkMatch = _linkPattern.firstMatch(source.substring(index));
      final linkAbsStart = linkMatch == null ? -1 : index + linkMatch.start;

      final ddPos = source.indexOf('**', index);
      final usPos = () {
        int i = index;
        while (i < source.length) {
          final single = source.indexOf('_', i);
          if (single == -1) return -1;
          final isDouble =
              single + 1 < source.length && source[single + 1] == '_';
          final prevOk =
              single == 0 ||
              !source
                  .substring(single - 1, single)
                  .contains(RegExp(r'[a-zA-Z0-9_\u0600-\u06FF]'));
          final nextOk =
              single + 1 >= source.length ||
              !source
                  .substring(single, isDouble ? single + 2 : single + 1)
                  .startsWith(RegExp(r'[a-zA-Z0-9_\u0600-\u06FF]'));
          if (isDouble) {
            if (prevOk &&
                (single + 2 >= source.length ||
                    !source
                        .substring(single + 2, single + 3)
                        .contains(RegExp(r'[a-zA-Z0-9_\u0600-\u06FF]')))) {
              return single;
            }
            i = single + 2;
            continue;
          }
          if (prevOk || nextOk) return single;
          i = single + 1;
        }
        return -1;
      }();
      final dusPos = () {
        int i = index;
        while (i < source.length) {
          final doubleUs = source.indexOf('__', i);
          if (doubleUs == -1) return -1;
          final prevOk =
              doubleUs == 0 ||
              !source
                  .substring(doubleUs - 1, doubleUs)
                  .contains(RegExp(r'[a-zA-Z0-9_\u0600-\u06FF]'));
          final afterOk =
              doubleUs + 2 >= source.length ||
              !source
                  .substring(doubleUs + 2, doubleUs + 3)
                  .contains(RegExp(r'[a-zA-Z0-9_\u0600-\u06FF]'));
          if (prevOk || afterOk) return doubleUs;
          i = doubleUs + 2;
        }
        return -1;
      }();

      int delimAbsStart = -1;
      String? delim;
      final candidates = <MapEntry<int, String>>[
        if (ddPos != -1) MapEntry(ddPos, '**'),
        if (dusPos != -1) MapEntry(dusPos, '__'),
        if (usPos != -1) MapEntry(usPos, '_'),
      ];
      if (candidates.isNotEmpty) {
        candidates.sort((a, b) => a.key.compareTo(b.key));
        delimAbsStart = candidates.first.key;
        delim = candidates.first.value;
      }

      final nextList = <int>[
        if (linkAbsStart != -1) linkAbsStart,
        if (delimAbsStart != -1) delimAbsStart,
      ];
      if (nextList.isEmpty) {
        sb.write(source.substring(index));
        index = source.length;
        break;
      }
      nextList.sort();
      final nextAbs = nextList.first;

      if (nextAbs > index) {
        sb.write(source.substring(index, nextAbs));
        index = nextAbs;
      }

      if (linkAbsStart == nextAbs && linkMatch != null) {
        flushPlain();
        final raw = linkMatch.group(0)!;
        final link = _stripTrailingPunctuation(raw);
        final trailing = raw.substring(link.length);
        final recognizer = TapGestureRecognizer()..onTap = () => _open(link);
        _recognizers.add(recognizer);
        final markerStyle = currentStyle();
        final existingDeco = markerStyle.decoration ?? TextDecoration.none;
        final combinedDeco = TextDecoration.combine([
          existingDeco,
          TextDecoration.underline,
        ]);
        final linkTextStyle = _linkStyle().copyWith(
          fontSize: markerStyle.fontSize,
          fontFamily: markerStyle.fontFamily,
          height: markerStyle.height,
          letterSpacing: markerStyle.letterSpacing,
          fontWeight: markerStyle.fontWeight,
          fontStyle: markerStyle.fontStyle,
          decoration: combinedDeco,
          decorationColor: AppColors.primary500Main,
        );
        spans.add(
          TextSpan(text: link, style: linkTextStyle, recognizer: recognizer),
        );
        if (trailing.isNotEmpty) {
          spans.add(TextSpan(text: trailing, style: markerStyle));
        }
        index = linkAbsStart + linkMatch.group(0)!.length;
        continue;
      }

      if (delimAbsStart == nextAbs && delim != null) {
        // Treat `__` precedence before `_` so scanning does not split a
        // double-underscore into two single underscores incorrectly.
        int realEnd = index;
        String finalDelim = delim;
        if (source.startsWith('__', index)) {
          realEnd = index + 2;
          finalDelim = '__';
        } else if (source.startsWith('**', index)) {
          realEnd = index + 2;
          finalDelim = '**';
        } else {
          realEnd = index + 1;
          finalDelim = '_';
        }
        flushPlain();
        tryPushOrPopMarker(finalDelim);
        index = realEnd;
        continue;
      }

      sb.write(source[index]);
      index++;
    }

    flushPlain();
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

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final align = widget.style.alignment ?? TextAlign.start;

    return RichText(
      textAlign: align,
      text: TextSpan(children: _spans),
    );
  }
}
