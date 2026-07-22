/// Thrown when submitting a complaint/suggestion fails — either a transport
/// failure (network/timeout) or a rejected backend response.
class VendorComplaintsException implements Exception {
  const VendorComplaintsException([this.message, this.statusCode]);

  final String? message;
  final int? statusCode;

  bool get isValidationFailure => statusCode == 422;
  bool get hasMessage => message != null && message!.trim().isNotEmpty;
}
