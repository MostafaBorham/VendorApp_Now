import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';

abstract interface class VendorAuthRepository {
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

  Future<void> logout();

  Future<void> updateStoreStatus(bool isOpen);
}
