import 'package:nowdelivery_vendor_app/core/mappers/localized_text_payload_mapper.dart';

import '../../domain/models/legal_document_content.dart';
import 'faq_payload_mapper.dart';

class LegalDocumentContentPayloadMapper {
  static LegalDocumentContent fromMap(Map<String, dynamic> json) {
    final content = json['content'];
    final sections = content is Map<String, dynamic> ? content : const {};

    return LegalDocumentContent(
      privacy: LocalizedTextPayloadMapper.fromMap(
        sections['privacy'] as Map<String, dynamic>?,
      ),
      terms: LocalizedTextPayloadMapper.fromMap(
        sections['terms'] as Map<String, dynamic>?,
      ),
      faqs: FaqPayloadMapper.listFromRaw(json['faqs']),
    );
  }

  static Map<String, dynamic> toMap(LegalDocumentContent value) {
    return {
      'content': {
        'privacy': LocalizedTextPayloadMapper.toMap(value.privacy),
        'terms': LocalizedTextPayloadMapper.toMap(value.terms),
      },
      'faqs': FaqPayloadMapper.listToMaps(value.faqs),
    };
  }
}
