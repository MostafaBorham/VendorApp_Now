import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/validation/name_validator.dart';

String applyNameOnly(String input) => nameInputFormatters
    .fold(
      TextEditingValue(text: input),
      (value, f) => f.formatEditUpdate(TextEditingValue.empty, value),
    )
    .text;

void main() {
  test('nameInputFormatters keep letters and spaces, drop digits and '
      'punctuation', () {
    expect(applyNameOnly('Basem Elsawah'), 'Basem Elsawah');
    expect(applyNameOnly('باسم السواح'), 'باسم السواح');
    expect(applyNameOnly('B4sem@2!'), 'Bsem');
  });
}
