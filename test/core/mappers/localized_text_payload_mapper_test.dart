import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/mappers/localized_text_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/data/mappers/legal_document_content_payload_mapper.dart';

void main() {
  group('LocalizedTextPayloadMapper', () {
    test('fromMap tolerates non-string locale fields', () {
      expect(
        () => LocalizedTextPayloadMapper.fromMap({
          'ar': 123,
          'en': {'value': 'hello'},
          'version': '7',
          'updated_at': '2024-01-01T00:00:00Z',
        }),
        returnsNormally,
      );

      final text = LocalizedTextPayloadMapper.fromMap({
        'ar': 123,
        'en': {'value': 'hello'},
      });
      expect(text.ar, isEmpty);
      expect(text.en, isEmpty);
    });
  });

  group('LegalDocumentContentPayloadMapper', () {
    test('fromMap tolerates non-map privacy/terms sections', () {
      expect(
        () => LegalDocumentContentPayloadMapper.fromMap({
          'content': {'privacy': 'not-a-map', 'terms': 42},
          'faqs': const [],
        }),
        returnsNormally,
      );
    });
  });
}
