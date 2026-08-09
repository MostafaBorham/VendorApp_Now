import '../../domain/entities/vendor_session.dart';

/// Read/write access to the authenticated vendor's profile.
///
/// The vendor's profile *is* the auth session identity — every endpoint returns
/// a [VendorSession] — so this contract is segregated from [VendorAuthRepository]
/// (ISP) but implemented by the same auth repository. The `profile` feature
/// depends on this contract; auth owns it, mirroring how auth owns the session
/// store consumed across features.
abstract interface class VendorProfileRepository {
  Future<VendorSession> fetchProfileDetails({String? lang});

  Future<VendorSession> updateProfile({
    required String name,
    required String nameLocale,
    String? phone,
    String? lang,
  });

  Future<VendorSession> uploadLogo({required String imagePath, String? lang});
}
