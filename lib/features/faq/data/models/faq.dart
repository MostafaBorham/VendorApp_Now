import '../../../legal_document/data/models/legal_document_content.dart';

class Faq {
  const Faq({required this.id, required this.question, required this.answer});

  final int id;
  final LocalizedText question;
  final LocalizedText answer;

  factory Faq.fromJson(Map<String, dynamic> json) {
    return Faq(
      id: (json['id'] as num?)?.toInt() ?? 0,
      question: LocalizedText.fromJson(
        json['question'] as Map<String, dynamic>?,
      ),
      answer: LocalizedText.fromJson(json['answer'] as Map<String, dynamic>?),
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'question': question.toJson(), 'answer': answer.toJson()};
  }

  static List<Faq> listFromJson(Object? rawFaqs) {
    return rawFaqs is List
        ? rawFaqs.whereType<Map<String, dynamic>>().map(Faq.fromJson).toList()
        : const <Faq>[];
  }

  static List<Map<String, dynamic>> listToJson(List<Faq> faqs) {
    return faqs.map((faq) => faq.toJson()).toList();
  }
}
