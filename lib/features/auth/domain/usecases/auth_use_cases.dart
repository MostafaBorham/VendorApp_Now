import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';

import '../contracts/vendor_auth_repository.dart';
import '../../domain/models/vendor_session.dart';

class LoginVendorUseCase {
  const LoginVendorUseCase(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<AppResult<VendorSession>> call({
    required EmailAddress email,
    required String password,
    bool remember = false,
  }) {
    return guardAppResult(
      () => _repository.login(
        email: email.value,
        password: password,
        remember: remember,
      ),
    );
  }
}

class RestoreVendorSessionUseCase {
  const RestoreVendorSessionUseCase(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<AppResult<VendorSession?>> call() {
    return guardAppResult(_repository.restoreSession);
  }
}

class RequestPasswordResetOtpUseCase {
  const RequestPasswordResetOtpUseCase(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<AppResult<void>> call({required EmailAddress email}) {
    return guardAppResult(
      () => _repository.requestPasswordResetOtp(email: email.value),
    );
  }
}

class VerifyPasswordResetOtpUseCase {
  const VerifyPasswordResetOtpUseCase(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<AppResult<String>> call({
    required EmailAddress email,
    required String code,
  }) {
    return guardAppResult(
      () => _repository.verifyPasswordResetOtp(email: email.value, code: code),
    );
  }
}

class ChangeVendorPasswordUseCase {
  const ChangeVendorPasswordUseCase(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<AppResult<void>> call({
    required Password password,
    EmailAddress? email,
    String? resetToken,
  }) {
    return guardAppResult(
      () => _repository.changePassword(
        password: password.value,
        email: email?.value,
        resetToken: resetToken,
      ),
    );
  }
}

class FetchVendorProfileDetailsUseCase {
  const FetchVendorProfileDetailsUseCase(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<AppResult<VendorSession>> call({String? lang}) {
    return guardAppResult(() => _repository.fetchProfileDetails(lang: lang));
  }
}

class UpdateVendorProfileUseCase {
  const UpdateVendorProfileUseCase(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<AppResult<VendorSession>> call({
    required String name,
    required String nameLocale,
    SaudiPhoneNumber? phone,
    String? lang,
  }) {
    return guardAppResult(
      () => _repository.updateProfile(
        name: name,
        nameLocale: nameLocale,
        phone: phone?.value,
        lang: lang,
      ),
    );
  }
}

class UploadVendorLogoUseCase {
  const UploadVendorLogoUseCase(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<AppResult<VendorSession>> call({
    required String imagePath,
    String? lang,
  }) {
    return guardAppResult(
      () => _repository.uploadLogo(imagePath: imagePath, lang: lang),
    );
  }
}

class LogoutVendorUseCase {
  const LogoutVendorUseCase(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<AppResult<void>> call() {
    return guardAppResult(_repository.logout);
  }
}

class UpdateVendorStoreStatusUseCase {
  const UpdateVendorStoreStatusUseCase(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<AppResult<void>> call(bool isOpen) {
    return guardAppResult(() => _repository.updateStoreStatus(isOpen));
  }
}
