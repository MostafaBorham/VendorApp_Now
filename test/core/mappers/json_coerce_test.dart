import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';

void main() {
  group('coerceInt', () {
    test('returns an int unchanged', () => expect(coerceInt(42), 42));
    test('parses a numeric string', () => expect(coerceInt('7'), 7));
    test('falls back to 0 by default on non-numeric', () {
      expect(coerceInt('abc'), 0);
      expect(coerceInt(null), 0);
      expect(coerceInt(1.5), 0); // a double is not an int and '1.5' won't parse
    });
    test('honours a custom fallback', () {
      expect(coerceInt(null, fallback: 3), 3);
      expect(coerceInt('nope', fallback: 3), 3);
    });
  });

  group('coerceDateTime', () {
    test('parses an ISO-8601 string to a local DateTime', () {
      final parsed = coerceDateTime('2026-07-30T10:00:00Z');
      expect(parsed, isNotNull);
      expect(parsed!.isUtc, isFalse);
      expect(parsed, DateTime.parse('2026-07-30T10:00:00Z').toLocal());
    });
    test('returns null for empty / non-string / unparsable', () {
      expect(coerceDateTime(''), isNull);
      expect(coerceDateTime(null), isNull);
      expect(coerceDateTime(123), isNull);
      expect(coerceDateTime('not-a-date'), isNull);
    });
  });

  group('coerceString', () {
    test('returns a string unchanged', () => expect(coerceString('hi'), 'hi'));
    test('falls back to empty by default', () {
      expect(coerceString(null), '');
      expect(coerceString(42), '');
    });
    test('honours a custom fallback', () {
      expect(coerceString(null, fallback: 'draft'), 'draft');
    });
  });
}
