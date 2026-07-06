import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';

abstract final class VendorAuthMessageMapper {
  static String forgotPassword(
    AppLocalizations l10n,
    VendorAuthException error,
  ) {
    switch (error.code) {
      case VendorAuthException.suspendedCode:
        return l10n.loginSuspendedError;
      case VendorAuthException.invalidCredentialsCode:
      case VendorAuthException.invalidOtpCode:
      case VendorAuthException.validationCode:
        return l10n.forgotPasswordRequestError;
      case VendorAuthException.rateLimitedCode:
        return l10n.authTooManyAttemptsError;
      case VendorAuthException.networkCode:
        return l10n.loginNetworkError;
      default:
        return l10n.loginUnexpectedError;
    }
  }

  static String verification(AppLocalizations l10n, VendorAuthException error) {
    switch (error.code) {
      case VendorAuthException.suspendedCode:
        return l10n.loginSuspendedError;
      case VendorAuthException.rateLimitedCode:
        return l10n.authTooManyAttemptsError;
      case VendorAuthException.invalidCredentialsCode:
      case VendorAuthException.invalidOtpCode:
      case VendorAuthException.validationCode:
        return l10n.forgotPasswordRequestError;
      case VendorAuthException.networkCode:
        return l10n.loginNetworkError;
      default:
        return l10n.loginUnexpectedError;
    }
  }

  static String createPassword(
    AppLocalizations l10n,
    VendorAuthException error,
  ) {
    switch (error.code) {
      case VendorAuthException.suspendedCode:
        return l10n.loginSuspendedError;
      case VendorAuthException.rateLimitedCode:
        return l10n.authTooManyAttemptsError;
      case VendorAuthException.invalidOtpCode:
        return l10n.invalidVerificationCode;
      case VendorAuthException.validationCode:
        return l10n.authPasswordPolicyError;
      case VendorAuthException.networkCode:
        return l10n.loginNetworkError;
      default:
        return l10n.loginUnexpectedError;
    }
  }
}
