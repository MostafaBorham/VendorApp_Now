import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';

class Faq {
  const Faq({required this.id, required this.question, required this.answer});

  final int id;
  final LocalizedText question;
  final LocalizedText answer;
}
