import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/validation/phone_validator.dart';

String applyPhoneOnly(String input) => phoneInputFormatters
    .fold(
      TextEditingValue(text: input),
      (value, f) => f.formatEditUpdate(TextEditingValue.empty, value),
    )
    .text;

void main() {
  test(
    'phoneInputFormatters keep at most 10 digits and drop everything else',
    () {
      expect(applyPhoneOnly('0500000000'), '0500000000');
      expect(applyPhoneOnly('050 000-0000'), '0500000000');
      expect(applyPhoneOnly('05000000009999'), '0500000000');
      expect(applyPhoneOnly('abc'), '');
    },
  );
}
