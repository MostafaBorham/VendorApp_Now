class VendorProductsException implements Exception {
  const VendorProductsException([this.message, this.statusCode])
    : isTransportFailure = false;

  const VendorProductsException.transportFailure([this.message])
    : statusCode = null,
      isTransportFailure = true;

  final String? message;

  final int? statusCode;
  final bool isTransportFailure;

  bool get isConflict => statusCode == 409;
  bool get isNetworkFailure => isTransportFailure;
}
