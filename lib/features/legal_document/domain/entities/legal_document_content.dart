export 'package:nowdelivery_vendor_app/core/models/localized_text.dart';

import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';

import '../../../faq/domain/entities/faq.dart';

/// Which of the two legal documents a [LegalDocumentScreen] is showing.
enum LegalDocumentKind {
  privacy,
  terms;

  LocalizedText select(LegalDocumentContent content) => switch (this) {
    LegalDocumentKind.privacy => content.privacy,
    LegalDocumentKind.terms => content.terms,
  };
}

/// The vendor app's Privacy Policy, Terms & Conditions, and FAQ content, as
/// published by the backend's Application Information module.
class LegalDocumentContent {
  const LegalDocumentContent({
    required this.privacy,
    required this.terms,
    this.faqs = const [],
  });

  final LocalizedText privacy;
  final LocalizedText terms;
  final List<Faq> faqs;
}
