enum VendorOrdersFailureKind {
  network,
  unauthenticated,
  validation,
  server,
  unknown,
}

class VendorOrdersException implements Exception {
  const VendorOrdersException([this.message, this.statusCode])
    : isTransportFailure = false;

  const VendorOrdersException.transportFailure([this.message])
    : statusCode = null,
      isTransportFailure = true;

  final String? message;

  final int? statusCode;

  final bool isTransportFailure;

  VendorOrdersFailureKind get kind {
    if (isTransportFailure) return VendorOrdersFailureKind.network;

    final code = statusCode;
    if (code == null) return VendorOrdersFailureKind.unknown;
    if (code == 401) return VendorOrdersFailureKind.unauthenticated;
    if (code == 400 || code == 422) return VendorOrdersFailureKind.validation;
    if (code >= 500) return VendorOrdersFailureKind.server;
    return VendorOrdersFailureKind.unknown;
  }

  bool get isNetworkFailure => kind == VendorOrdersFailureKind.network;
}
