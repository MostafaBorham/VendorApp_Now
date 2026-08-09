import 'package:nowdelivery_vendor_app/core/mappers/localized_text_payload_mapper.dart';

import '../../domain/entities/application_information.dart';
import 'faq_payload_mapper.dart';

class ApplicationInformationPayloadMapper {
  static ApplicationInformation fromMap(Map<String, dynamic> json) {
    final content = json['content'];
    final sections = content is Map<String, dynamic> ? content : const {};
    final privacy = sections['privacy'];
    final terms = sections['terms'];

    return ApplicationInformation(
      privacy: LocalizedTextPayloadMapper.fromMap(
        privacy is Map<String, dynamic> ? privacy : null,
      ),
      terms: LocalizedTextPayloadMapper.fromMap(
        terms is Map<String, dynamic> ? terms : null,
      ),
      faqs: FaqPayloadMapper.listFromRaw(json['faqs']),
    );
  }

  static Map<String, dynamic> toMap(ApplicationInformation value) {
    return {
      'content': {
        'privacy': LocalizedTextPayloadMapper.toMap(value.privacy),
        'terms': LocalizedTextPayloadMapper.toMap(value.terms),
      },
      'faqs': FaqPayloadMapper.listToMaps(value.faqs),
    };
  }
}
