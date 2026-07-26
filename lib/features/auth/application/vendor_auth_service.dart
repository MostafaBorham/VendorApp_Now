import '../domain/contracts/vendor_auth_repository.dart';
import '../domain/models/vendor_session.dart';

class VendorAuthService {
  const VendorAuthService(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<VendorSession> login({
    required String email,
    required String password,
    bool remember = false,
  }) {
    return _repository.login(
      email: email,
      password: password,
      remember: remember,
    );
  }

  Future<VendorSession?> restoreSession() {
    return _repository.restoreSession();
  }

  Future<void> requestPasswordResetOtp({required String email}) {
    return _repository.requestPasswordResetOtp(email: email);
  }

  Future<String> verifyPasswordResetOtp({
    required String email,
    required String code,
  }) {
    return _repository.verifyPasswordResetOtp(email: email, code: code);
  }

  Future<void> changePassword({
    required String password,
    String? email,
    String? resetToken,
  }) {
    return _repository.changePassword(
      password: password,
      email: email,
      resetToken: resetToken,
    );
  }

  Future<VendorSession> fetchProfileDetails({String? lang}) {
    return _repository.fetchProfileDetails(lang: lang);
  }

  Future<VendorSession> updateProfile({
    required String name,
    required String nameLocale,
    String? phone,
    String? lang,
  }) {
    return _repository.updateProfile(
      name: name,
      nameLocale: nameLocale,
      phone: phone,
      lang: lang,
    );
  }

  Future<VendorSession> uploadLogo({required String imagePath, String? lang}) {
    return _repository.uploadLogo(imagePath: imagePath, lang: lang);
  }

  Future<void> logout() {
    return _repository.logout();
  }
}
