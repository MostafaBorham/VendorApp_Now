class VendorProductsException implements Exception {
  const VendorProductsException([this.message, this.statusCode]);

  final String? message;

  final int? statusCode;

  bool get isConflict => statusCode == 409;
}
