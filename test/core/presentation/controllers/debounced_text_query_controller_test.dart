import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/debounced_text_query_controller.dart';

void main() {
  test('publishes the final debounced query only once', () async {
    final emitted = <String>[];
    final controller = DebouncedTextQueryController(
      debounceDuration: const Duration(milliseconds: 20),
      onQueryChanged: emitted.add,
    );
    addTearDown(controller.dispose);

    controller.onTextChanged('su');
    controller.onTextChanged('supp');
    controller.onTextChanged('support');

    expect(controller.query, isEmpty);

    await Future<void>.delayed(const Duration(milliseconds: 30));

    expect(controller.query, 'support');
    expect(emitted, ['support']);
  });

  test('reset clears both the text field and published query', () async {
    final emitted = <String>[];
    final controller = DebouncedTextQueryController(
      debounceDuration: const Duration(milliseconds: 10),
      onQueryChanged: emitted.add,
    );
    addTearDown(controller.dispose);

    controller.textController.text = 'faq';
    controller.onTextChanged('faq');
    await Future<void>.delayed(const Duration(milliseconds: 20));

    controller.reset();

    expect(controller.textController.text, isEmpty);
    expect(controller.query, isEmpty);
    expect(emitted.last, isEmpty);
  });
}
