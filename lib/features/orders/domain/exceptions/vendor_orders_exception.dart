/// Thrown when a vendor orders request (fetch or status update) fails —
/// either the request itself failed (network/timeout) or the backend
/// rejected it.
class VendorOrdersException implements Exception {
  const VendorOrdersException([this.message, this.statusCode]);

  final String? message;

  /// The backend's HTTP status, when the exception came from a rejected
  /// response rather than a transport failure.
  final int? statusCode;
}
