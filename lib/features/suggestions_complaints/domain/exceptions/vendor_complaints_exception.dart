/// Broad classification of why a [VendorComplaintsException] was thrown,
/// derived from its [VendorComplaintsException.statusCode]. Mirrors
/// `VendorOrdersFailureKind`/`LegalContentFailureKind` — lets the UI show a
/// different message for "you're offline" than for a validation/server
/// failure, instead of one generic message (or worse, a raw transport-layer
/// string) for every failure.
enum VendorComplaintsFailureKind {
  /// The request never reached the backend at all (offline, DNS, timeout) —
  /// [VendorComplaintsException.statusCode] is null and
  /// [VendorComplaintsException.message], if set, is a raw transport-layer
  /// string never meant to be shown to a vendor as-is.
  network,

  /// The backend understood the request but rejected it as invalid (422) —
  /// e.g. a malformed email caught server-side. [message] here is the
  /// backend's own crafted, user-facing validation text.
  validation,

  /// The backend itself failed (5xx).
  server,

  /// Any other non-success status, or no stored token to submit with.
  unknown,
}

/// Thrown when submitting a complaint/suggestion fails — either a transport
/// failure (network/timeout) or a rejected backend response.
class VendorComplaintsException implements Exception {
  const VendorComplaintsException([this.message, this.statusCode]) : isTransportFailure = false;

  const VendorComplaintsException.transportFailure([this.message])
    : statusCode = null,
      isTransportFailure = true;

  /// For a validation/server rejection this is the backend's own
  /// user-facing message — safe to show as-is. For a transport failure it's
  /// a raw, technical string from the HTTP client and must never be shown
  /// directly (see [VendorComplaintsFailureKind.network]); callers should
  /// check [isNetworkFailure] before deciding whether [message] is
  /// presentable at all.
  final String? message;

  /// The backend's HTTP status, when the exception came from a rejected
  /// response rather than a transport failure. Null when the request never
  /// got a response at all.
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
  bool get isValidationFailure => kind == VendorComplaintsFailureKind.validation;
  bool get hasMessage => message != null && message!.trim().isNotEmpty;
}
