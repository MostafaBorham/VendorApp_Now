import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/entities/application_information.dart';

/// Which of the two legal documents a [LegalDocumentScreen] is showing.
enum LegalDocumentKind {
  privacy,
  terms;

  LocalizedText select(ApplicationInformation content) => switch (this) {
    LegalDocumentKind.privacy => content.privacy,
    LegalDocumentKind.terms => content.terms,
  };
}
