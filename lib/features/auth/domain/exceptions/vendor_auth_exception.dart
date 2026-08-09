class VendorAuthException implements Exception {
  const VendorAuthException._(this.code, [this.message]);

  static const String invalidCredentialsCode = 'invalid_credentials';
  static const String vendorOnlyCode = 'vendor_only';
  static const String networkCode = 'network';
  static const String serverCode = 'server';
  static const String mustChangePasswordCode = 'must_change_password';
  static const String suspendedCode = 'suspended';
  static const String invalidOtpCode = 'invalid_otp';
  static const String rateLimitedCode = 'rate_limited';
  static const String validationCode = 'validation';

  final String code;
  final String? message;

  /// The request never reached the backend at all (offline, DNS, timeout) —
  /// [message], if set, is a raw transport-layer string never meant to be
  /// shown to a vendor as-is. Mirrors `ApplicationInformationException.isNetworkFailure`
  /// / `VendorComplaintsException.isNetworkFailure`.
  bool get isNetworkFailure => code == networkCode;

  /// The backend itself failed (5xx) rather than rejecting the request.
  bool get isServerFailure => code == serverCode;

  /// Whether [message] is a backend-provided, presentable string — only
  /// meaningful when [isNetworkFailure] is false, since a network failure's
  /// message (when present) is a raw client-side string instead.
  bool get hasMessage => message != null && message!.trim().isNotEmpty;

  factory VendorAuthException.invalidCredentials([String? message]) {
    return VendorAuthException._(invalidCredentialsCode, message);
  }

  factory VendorAuthException.vendorOnly([String? message]) {
    return VendorAuthException._(vendorOnlyCode, message);
  }

  factory VendorAuthException.network([String? message]) {
    return VendorAuthException._(networkCode, message);
  }

  factory VendorAuthException.server([String? message]) {
    return VendorAuthException._(serverCode, message);
  }

  factory VendorAuthException.mustChangePassword([String? message]) {
    return VendorAuthException._(mustChangePasswordCode, message);
  }

  factory VendorAuthException.suspended([String? message]) {
    return VendorAuthException._(suspendedCode, message);
  }

  factory VendorAuthException.invalidOtp([String? message]) {
    return VendorAuthException._(invalidOtpCode, message);
  }

  factory VendorAuthException.rateLimited([String? message]) {
    return VendorAuthException._(rateLimitedCode, message);
  }

  factory VendorAuthException.validation([String? message]) {
    return VendorAuthException._(validationCode, message);
  }
}
