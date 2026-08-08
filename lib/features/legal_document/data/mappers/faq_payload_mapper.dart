import 'package:nowdelivery_vendor_app/core/mappers/localized_text_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/faq/domain/entities/faq.dart';

class FaqPayloadMapper {
  static Faq fromMap(Map<String, dynamic> json) {
    return Faq(
      id: (json['id'] as num?)?.toInt() ?? 0,
      question: LocalizedTextPayloadMapper.fromMap(
        json['question'] as Map<String, dynamic>?,
      ),
      answer: LocalizedTextPayloadMapper.fromMap(
        json['answer'] as Map<String, dynamic>?,
      ),
    );
  }

  static List<Faq> listFromRaw(Object? rawFaqs) {
    return rawFaqs is List
        ? rawFaqs.whereType<Map<String, dynamic>>().map(fromMap).toList()
        : const <Faq>[];
  }

  static Map<String, dynamic> toMap(Faq value) {
    return {
      'id': value.id,
      'question': LocalizedTextPayloadMapper.toMap(value.question),
      'answer': LocalizedTextPayloadMapper.toMap(value.answer),
    };
  }

  static List<Map<String, dynamic>> listToMaps(List<Faq> values) {
    return values.map(toMap).toList();
  }
}
