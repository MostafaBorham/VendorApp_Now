class VendorAuthException implements Exception {
  const VendorAuthException._(this.code, [this.message]);

  static const String invalidCredentialsCode = 'invalid_credentials';
  static const String vendorOnlyCode = 'vendor_only';
  static const String networkCode = 'network';
  static const String serverCode = 'server';

  final String code;
  final String? message;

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
}
