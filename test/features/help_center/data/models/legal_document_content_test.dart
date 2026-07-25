import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/faq/data/models/faq.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/data/models/legal_document_content.dart';

void main() {
  group('LocalizedText.fromJson', () {
    test('parses ar/en text, version and updated_at', () {
      final text = LocalizedText.fromJson({
        'ar': 'نص',
        'en': 'Text',
        'version': 2,
        'updated_at': '2026-03-15T10:00:00+00:00',
      });

      expect(text.ar, 'نص');
      expect(text.en, 'Text');
      expect(text.version, 2);
      expect(text.updatedAt, isNotNull);
    });

    test(
      'falls back to version 0 and a null updatedAt for a never-published section',
      () {
        final text = LocalizedText.fromJson({'ar': '', 'en': ''});

        expect(text.version, 0);
        expect(text.updatedAt, isNull);
      },
    );

    test('a malformed updated_at falls back to null instead of throwing', () {
      final text = LocalizedText.fromJson({
        'ar': '',
        'en': '',
        'version': 1,
        'updated_at': 'not-a-date',
      });

      expect(text.updatedAt, isNull);
    });

    test('null json falls back to safe defaults', () {
      final text = LocalizedText.fromJson(null);

      expect(text.ar, '');
      expect(text.en, '');
      expect(text.version, 0);
      expect(text.updatedAt, isNull);
    });
  });

  group('LocalizedText.forLocale', () {
    test('returns Arabic for an Arabic locale', () {
      const text = LocalizedText(ar: 'نص', en: 'Text');
      expect(text.forLocale(const Locale('ar')), 'نص');
    });

    test('returns English for any other locale', () {
      const text = LocalizedText(ar: 'نص', en: 'Text');
      expect(text.forLocale(const Locale('en')), 'Text');
      expect(text.forLocale(const Locale('fr')), 'Text');
    });
  });

  test('LocalizedText round-trips through toJson/fromJson', () {
    final original = LocalizedText(
      ar: 'نص',
      en: 'Text',
      version: 4,
      updatedAt: DateTime.utc(2026, 3, 15, 10),
    );

    final restored = LocalizedText.fromJson(original.toJson());

    expect(restored.ar, original.ar);
    expect(restored.en, original.en);
    expect(restored.version, original.version);
    // The model normalizes to local time (matching VendorOrder's identical
    // convention elsewhere) — compare the instant, not the UTC/local
    // representation, which DateTime's own `==` is sensitive to.
    expect(restored.updatedAt!.isAtSameMomentAs(original.updatedAt!), isTrue);
  });

  group('LegalDocumentContent.fromJson', () {
    test('parses privacy and terms sections from the content envelope', () {
      final content = LegalDocumentContent.fromJson({
        'content': {
          'privacy': {'ar': 'خصوصية', 'en': 'Privacy'},
          'terms': {'ar': 'شروط', 'en': 'Terms'},
        },
      });

      expect(content.privacy.en, 'Privacy');
      expect(content.terms.en, 'Terms');
    });

    test(
      'missing sections fall back to empty LocalizedText instead of throwing',
      () {
        final content = LegalDocumentContent.fromJson(const {});

        expect(content.privacy.en, '');
        expect(content.terms.en, '');
        expect(content.faqs, isEmpty);
      },
    );

    test('parses the top-level faqs array alongside the content envelope', () {
      final content = LegalDocumentContent.fromJson({
        'content': {
          'privacy': {'ar': 'خصوصية', 'en': 'Privacy'},
          'terms': {'ar': 'شروط', 'en': 'Terms'},
        },
        'faqs': [
          {
            'id': 3,
            'question': {'ar': 'سؤال', 'en': 'Question'},
            'answer': {'ar': 'إجابة', 'en': 'Answer'},
          },
        ],
      });

      expect(content.faqs, hasLength(1));
      expect(content.faqs.single.id, 3);
      expect(content.faqs.single.question.en, 'Question');
      expect(content.faqs.single.answer.en, 'Answer');
    });

    test(
      'a non-list faqs value falls back to an empty list instead of throwing',
      () {
        final content = LegalDocumentContent.fromJson({'faqs': 'not-a-list'});

        expect(content.faqs, isEmpty);
      },
    );
  });

  group('Faq.fromJson', () {
    test('parses id, question and answer', () {
      final faq = Faq.fromJson({
        'id': 7,
        'question': {'ar': 'سؤال', 'en': 'Question'},
        'answer': {'ar': 'إجابة', 'en': 'Answer'},
      });

      expect(faq.id, 7);
      expect(faq.question.ar, 'سؤال');
      expect(faq.answer.en, 'Answer');
    });

    test('a missing id falls back to 0 instead of throwing', () {
      final faq = Faq.fromJson(const {});

      expect(faq.id, 0);
      expect(faq.question.en, '');
      expect(faq.answer.en, '');
    });

    test('round-trips through toJson/fromJson', () {
      const original = Faq(
        id: 9,
        question: LocalizedText(ar: 'سؤال', en: 'Question'),
        answer: LocalizedText(ar: 'إجابة', en: 'Answer'),
      );

      final restored = Faq.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.question.en, original.question.en);
      expect(restored.answer.ar, original.answer.ar);
    });
  });

  group('LegalDocumentKind.select', () {
    test('privacy selects the privacy section', () {
      const content = LegalDocumentContent(
        privacy: LocalizedText(ar: '', en: 'Privacy'),
        terms: LocalizedText(ar: '', en: 'Terms'),
      );

      expect(LegalDocumentKind.privacy.select(content).en, 'Privacy');
      expect(LegalDocumentKind.terms.select(content).en, 'Terms');
    });
  });
}
