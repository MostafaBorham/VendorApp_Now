import 'package:flutter/widgets.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/debounced_text_query_controller.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/entities/faq.dart';

import '../../domain/utils/faq_text.dart';

class FaqSearchItem {
  const FaqSearchItem({
    required this.id,
    required this.sourceIndex,
    required this.question,
    required this.answer,
    required this.normalizedQuestion,
    required this.normalizedAnswer,
  });

  final int id;
  final int sourceIndex;
  final String question;
  final String answer;
  final String normalizedQuestion;
  final String normalizedAnswer;
}

class FaqSearchController {
  FaqSearchController() : queryController = DebouncedTextQueryController();

  final DebouncedTextQueryController queryController;

  Object? _cachedFaqSource;
  String? _cachedLocaleKey;
  List<FaqSearchItem> _cachedFaqItems = const [];

  List<FaqSearchItem> itemsFor(List<Faq> faqs, Locale locale) {
    final localeKey = locale.toLanguageTag();
    if (identical(_cachedFaqSource, faqs) && _cachedLocaleKey == localeKey) {
      return _cachedFaqItems;
    }

    _cachedFaqSource = faqs;
    _cachedLocaleKey = localeKey;
    _cachedFaqItems = List<FaqSearchItem>.generate(faqs.length, (index) {
      final faq = faqs[index];
      final question = faq.question.forLocale(locale);
      final answer = faqAnswerToPlainText(faq.answer.forLocale(locale));
      return FaqSearchItem(
        id: faq.id,
        sourceIndex: index,
        question: question,
        answer: answer,
        normalizedQuestion: question.toLowerCase(),
        normalizedAnswer: answer.toLowerCase(),
      );
    }, growable: false);
    return _cachedFaqItems;
  }

  List<FaqSearchItem> visibleItems(List<FaqSearchItem> items, String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return items;
    }

    return items
        .where(
          (item) =>
              item.normalizedQuestion.contains(normalizedQuery) ||
              item.normalizedAnswer.contains(normalizedQuery),
        )
        .toList(growable: false);
  }

  void dispose() {
    queryController.dispose();
  }
}
