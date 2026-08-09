import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';

abstract final class VendorAuthMessageMapper {
  static String login(AppLocalizations l10n, Object error) {
    switch (_codeOf(error)) {
      case VendorAuthException.invalidCredentialsCode:
        return l10n.loginInvalidCredentials;
      case VendorAuthException.vendorOnlyCode:
        return l10n.loginVendorOnlyError;
      case VendorAuthException.suspendedCode:
        // 423 covers both an admin suspension and a temporary lockout after
        // too many failed attempts. The backend sends the precise, localized
        // message (e.g. "try again in N minutes"), so prefer it and only fall
        // back to the generic suspended text when it's absent.
        return _messageOf(error)?.isNotEmpty == true
            ? _messageOf(error)!
            : l10n.loginSuspendedError;
      case VendorAuthException.rateLimitedCode:
        return l10n.authTooManyAttemptsError;
      case VendorAuthException.networkCode:
        return l10n.loginNetworkError;
      default:
        return l10n.loginUnexpectedError;
    }
  }

  static String forgotPassword(AppLocalizations l10n, Object error) {
    switch (_codeOf(error)) {
      case VendorAuthException.suspendedCode:
        return l10n.loginSuspendedError;
      case VendorAuthException.invalidCredentialsCode:
      case VendorAuthException.invalidOtpCode:
      case VendorAuthException.validationCode:
        return _messageOf(error)?.isNotEmpty == true
            ? _messageOf(error)!
            : l10n.forgotPasswordRequestError;
      case VendorAuthException.rateLimitedCode:
        return l10n.authTooManyAttemptsError;
      case VendorAuthException.networkCode:
        return l10n.loginNetworkError;
      default:
        return l10n.loginUnexpectedError;
    }
  }

  static String verification(AppLocalizations l10n, Object error) {
    switch (_codeOf(error)) {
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

  static String createPassword(AppLocalizations l10n, Object error) {
    switch (_codeOf(error)) {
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

  static String? _messageOf(Object error) => switch (error) {
    AppFailure failure => failure.message,
    VendorAuthException exception => exception.message,
    _ => null,
  };

  static String _codeOf(Object error) => switch (error) {
    AppFailure failure => failure.code,
    VendorAuthException exception => exception.code,
    _ => 'unknown',
  };
}
