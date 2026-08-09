import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/features/auth/di/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/repositories/vendor_profile_repository.dart';

import '../domain/usecases/profile_use_cases.dart';

/// Feature composition root for profile. Profile has no data layer of its own —
/// the vendor's profile is the auth session identity — so [VendorProfileRepository]
/// is served by the auth repository.
final vendorProfileRepositoryProvider = Provider<VendorProfileRepository>((ref) {
  return ref.watch(authRepositoryProvider);
});

final fetchVendorProfileDetailsUseCaseProvider =
    Provider<FetchVendorProfileDetailsUseCase>((ref) {
      return FetchVendorProfileDetailsUseCase(
        ref.watch(vendorProfileRepositoryProvider),
      );
    });

final updateVendorProfileUseCaseProvider =
    Provider<UpdateVendorProfileUseCase>((ref) {
      return UpdateVendorProfileUseCase(
        ref.watch(vendorProfileRepositoryProvider),
      );
    });

final uploadVendorLogoUseCaseProvider = Provider<UploadVendorLogoUseCase>((ref) {
  return UploadVendorLogoUseCase(ref.watch(vendorProfileRepositoryProvider));
});
