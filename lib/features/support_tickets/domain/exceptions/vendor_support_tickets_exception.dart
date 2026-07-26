class VendorSupportTicketsException implements Exception {
  const VendorSupportTicketsException([this.message, this.statusCode])
    : isTransportFailure = false;

  const VendorSupportTicketsException.transportFailure([this.message])
    : statusCode = null,
      isTransportFailure = true;

  final String? message;
  final int? statusCode;
  final bool isTransportFailure;

  bool get isValidationFailure => statusCode == 422;
  bool get isNetworkFailure => isTransportFailure;
}
