import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/entities/faq.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/presentation/legal_document_kind.dart';
import 'package:nowdelivery_vendor_app/core/mappers/localized_text_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/application_information/data/mappers/faq_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/application_information/data/mappers/application_information_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/entities/application_information.dart';

void main() {
  group('LocalizedTextPayloadMapper.fromMap', () {
    test('parses ar/en text, version and updated_at', () {
      final text = LocalizedTextPayloadMapper.fromMap({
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
        final text = LocalizedTextPayloadMapper.fromMap({'ar': '', 'en': ''});

        expect(text.version, 0);
        expect(text.updatedAt, isNull);
      },
    );

    test('a malformed updated_at falls back to null instead of throwing', () {
      final text = LocalizedTextPayloadMapper.fromMap({
        'ar': '',
        'en': '',
        'version': 1,
        'updated_at': 'not-a-date',
      });

      expect(text.updatedAt, isNull);
    });

    test('null json falls back to safe defaults', () {
      final text = LocalizedTextPayloadMapper.fromMap(null);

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

  test('LocalizedText round-trips through the payload mapper', () {
    final original = LocalizedText(
      ar: 'نص',
      en: 'Text',
      version: 4,
      updatedAt: DateTime.utc(2026, 3, 15, 10),
    );

    final restored = LocalizedTextPayloadMapper.fromMap(
      LocalizedTextPayloadMapper.toMap(original),
    );

    expect(restored.ar, original.ar);
    expect(restored.en, original.en);
    expect(restored.version, original.version);
    // The model normalizes to local time (matching VendorOrder's identical
    // convention elsewhere) — compare the instant, not the UTC/local
    // representation, which DateTime's own `==` is sensitive to.
    expect(restored.updatedAt!.isAtSameMomentAs(original.updatedAt!), isTrue);
  });

  group('ApplicationInformationPayloadMapper.fromMap', () {
    test('parses privacy and terms sections from the content envelope', () {
      final content = ApplicationInformationPayloadMapper.fromMap({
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
        final content = ApplicationInformationPayloadMapper.fromMap(const {});

        expect(content.privacy.en, '');
        expect(content.terms.en, '');
        expect(content.faqs, isEmpty);
      },
    );

    test('parses the top-level faqs array alongside the content envelope', () {
      final content = ApplicationInformationPayloadMapper.fromMap({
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
        final content = ApplicationInformationPayloadMapper.fromMap({
          'faqs': 'not-a-list',
        });

        expect(content.faqs, isEmpty);
      },
    );
  });

  group('FaqPayloadMapper.fromMap', () {
    test('parses id, question and answer', () {
      final faq = FaqPayloadMapper.fromMap({
        'id': 7,
        'question': {'ar': 'سؤال', 'en': 'Question'},
        'answer': {'ar': 'إجابة', 'en': 'Answer'},
      });

      expect(faq.id, 7);
      expect(faq.question.ar, 'سؤال');
      expect(faq.answer.en, 'Answer');
    });

    test('a missing id falls back to 0 instead of throwing', () {
      final faq = FaqPayloadMapper.fromMap(const {});

      expect(faq.id, 0);
      expect(faq.question.en, '');
      expect(faq.answer.en, '');
    });

    test('round-trips through the payload mapper', () {
      const original = Faq(
        id: 9,
        question: LocalizedText(ar: 'سؤال', en: 'Question'),
        answer: LocalizedText(ar: 'إجابة', en: 'Answer'),
      );

      final restored = FaqPayloadMapper.fromMap(
        FaqPayloadMapper.toMap(original),
      );

      expect(restored.id, original.id);
      expect(restored.question.en, original.question.en);
      expect(restored.answer.ar, original.answer.ar);
    });
  });

  group('LegalDocumentKind.select', () {
    test('privacy selects the privacy section', () {
      const content = ApplicationInformation(
        privacy: LocalizedText(ar: '', en: 'Privacy'),
        terms: LocalizedText(ar: '', en: 'Terms'),
      );

      expect(LegalDocumentKind.privacy.select(content).en, 'Privacy');
      expect(LegalDocumentKind.terms.select(content).en, 'Terms');
    });
  });
}
