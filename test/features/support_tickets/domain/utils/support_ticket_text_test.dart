import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/utils/support_ticket_text.dart';

void main() {
  group('asInt', () {
    test('passes through an int unchanged', () {
      expect(asInt(42), 42);
    });

    test('parses a numeric string', () {
      expect(asInt('42'), 42);
    });

    test('defaults to 0 for anything unparseable', () {
      expect(asInt('not a number'), 0);
      expect(asInt(null), 0);
    });
  });

  group('sanitizeDescriptionText', () {
    test('strips tags the backend sanitizer may have kept', () {
      expect(
        sanitizeDescriptionText('<p>Hello <strong>world</strong></p>'),
        'Hello world',
      );
    });

    test('decodes HTML entities the backend encodes literal characters into '
        '(e.g. "Q&A" round-trips instead of showing as "Q&amp;A")', () {
      expect(sanitizeDescriptionText('Q&amp;A'), 'Q&A');
      expect(sanitizeDescriptionText('5 &lt; 10 &gt; 3'), '5 < 10 > 3');
      expect(sanitizeDescriptionText('&quot;quoted&quot;'), '"quoted"');
      expect(sanitizeDescriptionText('it&#39;s'), "it's");
      expect(sanitizeDescriptionText('it&#039;s'), "it's");
      expect(sanitizeDescriptionText('it&apos;s'), "it's");
    });

    test(
      'decodes &amp; last so literal escaped text is not double-decoded',
      () {
        // The source text literally contained the characters "&lt;" (already
        // escaped once by whoever typed it) — the sanitizer would have
        // encoded that ampersand too, producing "&amp;lt;". Decoding must
        // stop at "&lt;" (still text), not continue on into an actual "<".
        expect(sanitizeDescriptionText('&amp;lt;'), '&lt;');
      },
    );

    test('collapses runs of whitespace left behind by stripped tags', () {
      expect(
        sanitizeDescriptionText('<p>Hello</p>\n\n<p>World</p>'),
        'Hello World',
      );
    });
  });
}
