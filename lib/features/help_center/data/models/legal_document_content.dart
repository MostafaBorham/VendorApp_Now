import 'package:flutter/widgets.dart';

import '../../../faq/data/models/faq.dart';

/// Which of the two legal documents a [LegalDocumentScreen] is showing.
enum LegalDocumentKind {
  privacy,
  terms;

  LocalizedText select(LegalDocumentContent content) => switch (this) {
    LegalDocumentKind.privacy => content.privacy,
    LegalDocumentKind.terms => content.terms,
  };
}

/// A single piece of legal copy in both supported locales.
class LocalizedText {
  const LocalizedText({
    required this.ar,
    required this.en,
    this.version = 0,
    this.updatedAt,
  });

  final String ar;
  final String en;

  /// Bumped by one on every edit — 0 means this section has never been
  /// published (see `ApplicationInformationController::updateSection`).
  final int version;

  /// When this section was last edited. Null exactly when [version] is 0.
  final DateTime? updatedAt;

  factory LocalizedText.fromJson(Map<String, dynamic>? json) {
    return LocalizedText(
      ar: json?['ar'] as String? ?? '',
      en: json?['en'] as String? ?? '',
      version: _toInt(json?['version']),
      updatedAt: _toDateTime(json?['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ar': ar,
      'en': en,
      'version': version,
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// The copy in [locale]'s language, falling back to English for anything
  /// other than Arabic (matching the app's only two supported locales).
  String forLocale(Locale locale) => locale.languageCode == 'ar' ? ar : en;
}

int _toInt(Object? raw) {
  if (raw is int) return raw;
  return int.tryParse('$raw') ?? 0;
}

DateTime? _toDateTime(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}

/// The vendor app's Privacy Policy, Terms & Conditions, and FAQ content, as
/// published by the backend's Application Information module (the same
/// place admins edit the About page from) — one fetch of
/// `GET /api/v1/application-information?scope=vendor` covers all three, so
/// [LegalContentRepository] parses and caches them together instead of
/// making a separate request per section.
class LegalDocumentContent {
  const LegalDocumentContent({
    required this.privacy,
    required this.terms,
    this.faqs = const [],
  });

  final LocalizedText privacy;
  final LocalizedText terms;
  final List<Faq> faqs;

  factory LegalDocumentContent.fromJson(Map<String, dynamic> json) {
    final content = json['content'];
    final sections = content is Map<String, dynamic> ? content : const {};

    return LegalDocumentContent(
      privacy: LocalizedText.fromJson(
        sections['privacy'] as Map<String, dynamic>?,
      ),
      terms: LocalizedText.fromJson(sections['terms'] as Map<String, dynamic>?),
      faqs: Faq.listFromJson(json['faqs']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': {'privacy': privacy.toJson(), 'terms': terms.toJson()},
      'faqs': Faq.listToJson(faqs),
    };
  }
}
