import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/di/network_providers.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';

import '../data/repositories/vendor_auth_repository.dart';
import '../domain/usecases/auth_use_cases.dart';
import 'vendor_auth_service.dart';
import 'vendor_store_status_service.dart';

/// Feature composition root for auth: repository, transitional services,
/// and the application-facing use cases consumed by presentation.
final authRepositoryProvider = Provider<VendorAuthRepository>((ref) {
  final repository = VendorAuthRepository(
    client: ref.watch(httpClientProvider),
    localStorage: ref.watch(sessionStoreProvider),
    onSessionExpired: ref
        .watch(appSessionCoordinatorProvider)
        .handleSessionExpired,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final vendorStoreStatusServiceProvider = Provider<VendorStoreStatusService>((
  ref,
) {
  return VendorStoreStatusService(ref.watch(authRepositoryProvider));
});

final authServiceProvider = Provider<VendorAuthService>((ref) {
  return VendorAuthService(ref.watch(authRepositoryProvider));
});

final loginVendorUseCaseProvider = Provider<LoginVendorUseCase>((ref) {
  return LoginVendorUseCase(ref.watch(authRepositoryProvider));
});

final restoreVendorSessionUseCaseProvider =
    Provider<RestoreVendorSessionUseCase>((ref) {
      return RestoreVendorSessionUseCase(ref.watch(authRepositoryProvider));
    });

final requestPasswordResetOtpUseCaseProvider =
    Provider<RequestPasswordResetOtpUseCase>((ref) {
      return RequestPasswordResetOtpUseCase(ref.watch(authRepositoryProvider));
    });

final verifyPasswordResetOtpUseCaseProvider =
    Provider<VerifyPasswordResetOtpUseCase>((ref) {
      return VerifyPasswordResetOtpUseCase(ref.watch(authRepositoryProvider));
    });

final changeVendorPasswordUseCaseProvider =
    Provider<ChangeVendorPasswordUseCase>((ref) {
      return ChangeVendorPasswordUseCase(ref.watch(authRepositoryProvider));
    });

final fetchVendorProfileDetailsUseCaseProvider =
    Provider<FetchVendorProfileDetailsUseCase>((ref) {
      return FetchVendorProfileDetailsUseCase(
        ref.watch(authRepositoryProvider),
      );
    });

final updateVendorProfileUseCaseProvider = Provider<UpdateVendorProfileUseCase>(
  (ref) {
    return UpdateVendorProfileUseCase(ref.watch(authRepositoryProvider));
  },
);

final uploadVendorLogoUseCaseProvider = Provider<UploadVendorLogoUseCase>((
  ref,
) {
  return UploadVendorLogoUseCase(ref.watch(authRepositoryProvider));
});

final logoutVendorUseCaseProvider = Provider<LogoutVendorUseCase>((ref) {
  return LogoutVendorUseCase(ref.watch(authRepositoryProvider));
});

final updateVendorStoreStatusUseCaseProvider =
    Provider<UpdateVendorStoreStatusUseCase>((ref) {
      return UpdateVendorStoreStatusUseCase(ref.watch(authRepositoryProvider));
    });
