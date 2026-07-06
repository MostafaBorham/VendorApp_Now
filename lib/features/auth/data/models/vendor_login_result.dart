class VendorLoginResult {
  const VendorLoginResult({
    required this.mustChangePassword,
    required this.actorType,
  });

  final bool mustChangePassword;
  final String actorType;
}
