import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';

void main() {
  group('SaudiPhoneNumber.parse', () {
    test('normalizes the shapes the backend and users produce', () {
      for (final raw in [
        '0570747516',
        ' 0570747516 ',
        '570747516',
        '+966570747516',
        '00966570747516',
        '+966 57 074 7516',
      ]) {
        expect(SaudiPhoneNumber.parse(raw).value, '0570747516', reason: raw);
      }
    });

    test('still rejects what is not a Saudi mobile', () {
      for (final raw in ['', '0470747516', '057074751', '05707475160']) {
        expect(
          () => SaudiPhoneNumber.parse(raw),
          throwsA(isA<VendorAuthException>()),
          reason: raw,
        );
      }
    });
  });

  group('Password.parse', () {
    test('accepts a password meeting every rule', () {
      expect(Password.parse('NewVendorPass123').value, 'NewVendorPass123');
    });

    test('rejects passwords that miss any single rule', () {
      for (final raw in [
        'Ab1', // too short
        'lowercase123', // no uppercase
        'UPPERCASE123', // no lowercase
        'NoDigitsHere', // no number
      ]) {
        expect(
          () => Password.parse(raw),
          throwsA(isA<VendorAuthException>()),
          reason: raw,
        );
      }
    });

    test('predicates match parse (field checks agree with submit check)', () {
      const valid = 'NewVendorPass123';
      expect(Password.hasMinLength(valid), isTrue);
      expect(Password.hasNumber(valid), isTrue);
      expect(Password.hasUpperAndLower(valid), isTrue);
      expect(Password.isValid(valid), isTrue);
    });
  });
}
