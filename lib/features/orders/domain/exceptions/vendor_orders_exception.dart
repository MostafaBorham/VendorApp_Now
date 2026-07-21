/// Broad classification of why a [VendorOrdersException] was thrown, derived
/// from its [VendorOrdersException.statusCode]. Lets the UI show a different
/// message for "you're offline" versus "the server rejected this" instead of
/// one generic error for every failure.
enum VendorOrdersFailureKind {
  /// The request never reached the backend at all (offline, DNS, timeout) —
  /// [VendorOrdersException.statusCode] is null.
  network,

  /// The stored token was rejected (401) — the caller should already have
  /// signalled [SessionExpiryBus] before this is seen by UI code.
  unauthenticated,

  /// The backend understood the request but refused it as invalid — e.g. an
  /// illegal status transition (422/400).
  validation,

  /// The backend itself failed (5xx).
  server,

  /// Any other non-success status.
  unknown,
}

/// Thrown when a vendor orders request (fetch or status update) fails —
/// either the request itself failed (network/timeout) or the backend
/// rejected it.
///
/// [statusCode] alone can't tell a real transport failure (offline, DNS,
/// timeout) apart from the bare "something went wrong" fallback used for
/// non-network problems that also have no status (e.g. no stored token) —
/// both have a null status. [isTransportFailure] is set explicitly at the
/// one place that actually knows which one occurred
/// ([VendorApiTransport.send]'s `onTransportFailure`), via
/// [VendorOrdersException.transportFailure].
class VendorOrdersException implements Exception {
  const VendorOrdersException([this.message, this.statusCode]) : isTransportFailure = false;

  const VendorOrdersException.transportFailure([this.message])
    : statusCode = null,
      isTransportFailure = true;

  final String? message;

  /// The backend's HTTP status, when the exception came from a rejected
  /// response rather than a transport failure. Null when the request never
  /// got a response at all.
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
