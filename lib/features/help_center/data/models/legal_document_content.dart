import 'package:flutter/widgets.dart';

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
  const LocalizedText({required this.ar, required this.en});

  final String ar;
  final String en;

  factory LocalizedText.fromJson(Map<String, dynamic>? json) {
    return LocalizedText(
      ar: json?['ar'] as String? ?? '',
      en: json?['en'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'ar': ar, 'en': en};
  }

  /// The copy in [locale]'s language, falling back to English for anything
  /// other than Arabic (matching the app's only two supported locales).
  String forLocale(Locale locale) => locale.languageCode == 'ar' ? ar : en;
}

/// The vendor app's Privacy Policy and Terms & Conditions content, as
/// published by the backend's Application Information module (the same
/// place admins edit the About page and FAQs from).
class LegalDocumentContent {
  const LegalDocumentContent({required this.privacy, required this.terms});

  final LocalizedText privacy;
  final LocalizedText terms;

  factory LegalDocumentContent.fromJson(Map<String, dynamic> json) {
    final content = json['content'];
    final sections = content is Map<String, dynamic> ? content : const {};

    return LegalDocumentContent(
      privacy: LocalizedText.fromJson(
        sections['privacy'] as Map<String, dynamic>?,
      ),
      terms: LocalizedText.fromJson(sections['terms'] as Map<String, dynamic>?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'content': {'privacy': privacy.toJson(), 'terms': terms.toJson()},
    };
  }
}
