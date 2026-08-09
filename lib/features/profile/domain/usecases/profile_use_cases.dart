import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/repositories/vendor_profile_repository.dart';

class FetchVendorProfileDetailsUseCase {
  const FetchVendorProfileDetailsUseCase(this._repository);

  final VendorProfileRepository _repository;

  Future<AppResult<VendorSession>> call({String? lang}) {
    return guardAppResult(() => _repository.fetchProfileDetails(lang: lang));
  }
}

class UpdateVendorProfileUseCase {
  const UpdateVendorProfileUseCase(this._repository);

  final VendorProfileRepository _repository;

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

  final VendorProfileRepository _repository;

  Future<AppResult<VendorSession>> call({
    required String imagePath,
    String? lang,
  }) {
    return guardAppResult(
      () => _repository.uploadLogo(imagePath: imagePath, lang: lang),
    );
  }
}
