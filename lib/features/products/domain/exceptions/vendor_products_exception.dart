/// Thrown when a vendor products request (fetch or status update) fails —
/// either the request itself failed (network/timeout) or the backend
/// rejected it.
class VendorProductsException implements Exception {
  const VendorProductsException([this.message, this.statusCode]);

  final String? message;

  /// The backend's HTTP status, when the exception came from a rejected
  /// response rather than a transport failure. `409` means another request
  /// changed this product first (stale `lock_version`) — the caller should
  /// re-fetch rather than retry the same write.
  final int? statusCode;

  bool get isConflict => statusCode == 409;
}
