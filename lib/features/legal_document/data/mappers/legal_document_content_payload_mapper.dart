import 'package:nowdelivery_vendor_app/core/mappers/localized_text_payload_mapper.dart';

import '../../domain/entities/legal_document_content.dart';
import 'faq_payload_mapper.dart';

class LegalDocumentContentPayloadMapper {
  static LegalDocumentContent fromMap(Map<String, dynamic> json) {
    final content = json['content'];
    final sections = content is Map<String, dynamic> ? content : const {};
    final privacy = sections['privacy'];
    final terms = sections['terms'];

    return LegalDocumentContent(
      privacy: LocalizedTextPayloadMapper.fromMap(
        privacy is Map<String, dynamic> ? privacy : null,
      ),
      terms: LocalizedTextPayloadMapper.fromMap(
        terms is Map<String, dynamic> ? terms : null,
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
