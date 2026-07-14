import '../../domain/exceptions/vendor_auth_exception.dart';

/// Maps a non-success HTTP status (plus the decoded error body) onto the
/// matching [VendorAuthException]. Kept separate from transport so the same
/// mapping is reusable and independently testable.
abstract final class VendorAuthErrorMapper {
  static Never throwFromResponse(int statusCode, Map<String, dynamic> payload) {
    final message = payload['message'] as String?;

    switch (statusCode) {
      case 404:
        throw VendorAuthException.network(message);
      case 401:
        throw VendorAuthException.invalidCredentials(message);
      case 409:
        throw VendorAuthException.mustChangePassword(message);
      case 422:
        if (hasValidationErrors(payload)) {
          throw VendorAuthException.validation(message);
        }
        throw VendorAuthException.invalidOtp(message);
      case 423:
        throw VendorAuthException.suspended(message);
      case 403:
        throw VendorAuthException.vendorOnly(message);
      case 429:
        throw VendorAuthException.rateLimited(message);
      default:
        throw VendorAuthException.server(message);
    }
  }

  static bool hasValidationErrors(Map<String, dynamic> payload) {
    return payload['errors'] is Map && (payload['errors'] as Map).isNotEmpty;
  }
}
