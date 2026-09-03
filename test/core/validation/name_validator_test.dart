import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/validation/name_validator.dart';

String _apply(List<TextInputFormatter> formatters, String input) => formatters
    .fold(
      TextEditingValue(text: input),
      (value, f) => f.formatEditUpdate(TextEditingValue.empty, value),
    )
    .text;

String applyNameOnly(String input) => _apply(nameInputFormatters, input);

String applyStoreName(String input) => _apply(storeNameInputFormatters, input);

void main() {
  test('nameInputFormatters keep letters and spaces, drop digits and '
      'punctuation', () {
    expect(applyNameOnly('Basem Elsawah'), 'Basem Elsawah');
    expect(applyNameOnly('باسم السواح'), 'باسم السواح');
    expect(applyNameOnly('B4sem@2!'), 'Bsem');
  });

  test('storeNameInputFormatters keep letters, digits and spaces, drop '
      'punctuation', () {
    expect(applyStoreName('Store 24'), 'Store 24');
    expect(applyStoreName('متجر 24'), 'متجر 24');
    expect(applyStoreName('B4sem@2!'), 'B4sem2');
  });
}
