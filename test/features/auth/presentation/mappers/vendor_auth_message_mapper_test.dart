import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations_en.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/mappers/vendor_auth_message_mapper.dart';

void main() {
  group('VendorAuthMessageMapper', () {
    final l10n = AppLocalizationsEn();

    test('forgotPassword maps suspended errors to the suspended message', () {
      final message = VendorAuthMessageMapper.forgotPassword(
        l10n,
        VendorAuthException.suspended(),
      );

      expect(message, l10n.loginSuspendedError);
    });

    test('verification maps suspended errors to the suspended message', () {
      final message = VendorAuthMessageMapper.verification(
        l10n,
        VendorAuthException.suspended(),
      );

      expect(message, l10n.loginSuspendedError);
    });

    test('createPassword maps suspended errors to the suspended message', () {
      final message = VendorAuthMessageMapper.createPassword(
        l10n,
        VendorAuthException.suspended(),
      );

      expect(message, l10n.loginSuspendedError);
    });
  });
}
