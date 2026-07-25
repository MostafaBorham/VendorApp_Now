import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/faq/domain/utils/faq_text.dart';

void main() {
  group('faqAnswerToPlainText', () {
    test('strips whitelisted formatting tags', () {
      final result = faqAnswerToPlainText(
        '<p>You can <strong>track</strong> your <em>order</em> from the app.</p>',
      );

      expect(result, 'You can track your order from the app.');
    });

    test('turns <br> and block-closing tags into line breaks', () {
      final result = faqAnswerToPlainText(
        '<p>First line.</p><p>Second line.</p>',
      );

      expect(result, 'First line.\nSecond line.');
    });

    test('turns list items into separate lines', () {
      final result = faqAnswerToPlainText(
        '<ul><li>Step one</li><li>Step two</li></ul>',
      );

      expect(result, 'Step one\nStep two');
    });

    test(
      'decodes HTML entities the backend sanitizer encodes literal characters into',
      () {
        final result = faqAnswerToPlainText('Orders &amp; Returns FAQ');

        expect(result, 'Orders & Returns FAQ');
      },
    );

    test(
      'decodes &amp; last so literal escaped text is not double-decoded',
      () {
        final result = faqAnswerToPlainText('Use &amp;lt; as a literal &lt;');

        expect(result, 'Use &lt; as a literal <');
      },
    );

    test('collapses blank lines left behind by stripped block tags', () {
      final result = faqAnswerToPlainText(
        '<p></p><p>Only this remains.</p><p></p>',
      );

      expect(result, 'Only this remains.');
    });
  });
}
