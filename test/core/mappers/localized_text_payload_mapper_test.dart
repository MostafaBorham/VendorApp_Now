import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/mappers/localized_text_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/application_information/data/mappers/application_information_payload_mapper.dart';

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

  group('ApplicationInformationPayloadMapper', () {
    test('fromMap tolerates non-map privacy/terms sections', () {
      expect(
        () => ApplicationInformationPayloadMapper.fromMap({
          'content': {'privacy': 'not-a-map', 'terms': 42},
          'faqs': const [],
        }),
        returnsNormally,
      );
    });
  });
}
