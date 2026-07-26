enum VendorComplaintsFailureKind { network, validation, server, unknown }

class VendorComplaintsException implements Exception {
  const VendorComplaintsException([this.message, this.statusCode])
    : isTransportFailure = false;

  const VendorComplaintsException.transportFailure([this.message])
    : statusCode = null,
      isTransportFailure = true;

  final String? message;

  final int? statusCode;

  final bool isTransportFailure;

  VendorComplaintsFailureKind get kind {
    if (isTransportFailure) return VendorComplaintsFailureKind.network;

    final code = statusCode;
    if (code == null) return VendorComplaintsFailureKind.unknown;
    if (code == 422) return VendorComplaintsFailureKind.validation;
    if (code >= 500) return VendorComplaintsFailureKind.server;
    return VendorComplaintsFailureKind.unknown;
  }

  bool get isNetworkFailure => kind == VendorComplaintsFailureKind.network;
  bool get isValidationFailure =>
      kind == VendorComplaintsFailureKind.validation;
  bool get hasMessage => message != null && message!.trim().isNotEmpty;
}
