import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/constants/enums.dart';
import 'package:nowdelivery_vendor_app/core/l10n/local.dart';
import 'package:nowdelivery_vendor_app/features/auth/di/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/repositories/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/repositories/vendor_profile_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/usecases/auth_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/controllers/vendor_profile_provider.dart';
import 'package:nowdelivery_vendor_app/features/profile/di/profile_providers.dart';
import 'package:nowdelivery_vendor_app/features/profile/domain/usecases/profile_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/profile/presentation/controllers/vendor_profile_provider.dart';

const _baseSession = VendorSession(
  token: 'token',
  actorType: 'vendor',
  vendorId: 7,
  email: 'vendor@test.com',
  mustChangePassword: false,
  storeNameTranslations: {'en': 'Vendor'},
  ownerName: 'Owner',
);

class _FakeAppLocalizationViewModel extends AppLocalizationViewModel {
  @override
  Future<AppLocalizationState> build() async {
    return const AppLocalizationState(lang: AppLanguages.en);
  }
}

class _FakeVendorAuthRepository
    implements VendorAuthRepository, VendorProfileRepository {
  int restoreSessionCalls = 0;
  int fetchProfileDetailsCalls = 0;

  @override
  Future<VendorSession> login({
    required String email,
    required String password,
    bool remember = false,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<VendorSession?> restoreSession() async {
    restoreSessionCalls++;
    return _baseSession;
  }

  @override
  Future<void> requestPasswordResetOtp({required String email}) async {
    throw UnimplementedError();
  }

  @override
  Future<String> verifyPasswordResetOtp({
    required String email,
    required String code,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> changePassword({
    required String password,
    String? email,
    String? resetToken,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<VendorSession> fetchProfileDetails({String? lang}) async {
    fetchProfileDetailsCalls++;
    return _baseSession;
  }

  @override
  Future<VendorSession> updateProfile({
    required Map<String, String> nameTranslations,
    String? phone,
    String? lang,
  }) async {
    return _baseSession;
  }

  @override
  Future<VendorSession> uploadLogo({
    required String imagePath,
    String? lang,
  }) async {
    return _baseSession;
  }

  @override
  Future<void> logout() async {
    throw UnimplementedError();
  }

  @override
  Future<void> updateStoreStatus(bool isOpen) async {
    throw UnimplementedError();
  }
}

void main() {
  test('saving the profile invalidates both profile snapshots so orders and '
      'profile screens refetch consistently', () async {
    final repository = _FakeVendorAuthRepository();
    final container = ProviderContainer(
      overrides: [
        appLocalizationProvider.overrideWith(_FakeAppLocalizationViewModel.new),
        restoreVendorSessionUseCaseProvider.overrideWith(
          (ref) => RestoreVendorSessionUseCase(repository),
        ),
        fetchVendorProfileDetailsUseCaseProvider.overrideWith(
          (ref) => FetchVendorProfileDetailsUseCase(repository),
        ),
        updateVendorProfileUseCaseProvider.overrideWith(
          (ref) => UpdateVendorProfileUseCase(repository),
        ),
      ],
    );
    addTearDown(container.dispose);

    final authSubscription = container.listen(vendorProfileProvider, (_, _) {});
    final detailsSubscription = container.listen(
      vendorProfileDetailsProvider,
      (_, _) {},
    );
    addTearDown(authSubscription.close);
    addTearDown(detailsSubscription.close);

    await container.read(vendorProfileProvider.future);
    await container.read(vendorProfileDetailsProvider.future);
    final initialRestoreCalls = repository.restoreSessionCalls;
    final initialDetailsCalls = repository.fetchProfileDetailsCalls;

    await container
        .read(vendorProfileSaveProvider.notifier)
        .save(nameEn: 'Updated vendor', nameAr: 'مورد محدث');

    await container.read(vendorProfileProvider.future);
    await container.read(vendorProfileDetailsProvider.future);

    expect(repository.restoreSessionCalls, greaterThan(initialRestoreCalls));
    expect(
      repository.fetchProfileDetailsCalls,
      greaterThan(initialDetailsCalls),
    );
  });
}
