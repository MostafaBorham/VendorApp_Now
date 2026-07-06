class VendorSession {
  const VendorSession({
    required this.token,
    required this.actorType,
    required this.vendorId,
    required this.email,
    required this.mustChangePassword,
  });

  final String token;
  final String actorType;
  final int vendorId;
  final String email;
  final bool mustChangePassword;
}
