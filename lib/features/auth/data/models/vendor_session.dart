class VendorSession {
  const VendorSession({
    required this.token,
    required this.actorType,
    required this.vendorId,
    required this.email,
    required this.mustChangePassword,
    this.isOpen = false,
    this.storeName,
    this.logoUrl,
    this.ownerName,
  });

  final String token;
  final String actorType;
  final int vendorId;
  final String email;
  final bool mustChangePassword;

  final bool isOpen;
  final String? storeName;
  final String? logoUrl;
  final String? ownerName;
}
