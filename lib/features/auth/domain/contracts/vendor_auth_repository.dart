import 'package:nowdelivery_vendor_app/features/auth/domain/models/vendor_session.dart';

abstract interface class VendorAuthRepositoryContract {
  Future<VendorSession> login({
    required String email,
    required String password,
    bool remember = false,
  });

  Future<VendorSession?> restoreSession();

  Future<void> requestPasswordResetOtp({required String email});

  Future<String> verifyPasswordResetOtp({
    required String email,
    required String code,
  });

  Future<void> changePassword({
    required String password,
    String? email,
    String? resetToken,
  });

  Future<VendorSession> fetchProfileDetails({String? lang});

  Future<VendorSession> updateProfile({
    required String name,
    required String nameLocale,
    String? phone,
    String? lang,
  });

  Future<VendorSession> uploadLogo({
    required String imagePath,
    String? lang,
  });

  Future<void> logout();

  Future<void> updateStoreStatus(bool isOpen);
}
