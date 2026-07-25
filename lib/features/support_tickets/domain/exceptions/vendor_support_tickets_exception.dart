class VendorSupportTicketsException implements Exception {
  const VendorSupportTicketsException([this.message, this.statusCode]);

  final String? message;
  final int? statusCode;

  bool get isValidationFailure => statusCode == 422;
}

