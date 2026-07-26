import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/local.dart';
import '../../../auth/data/models/vendor_session.dart';
import '../../../auth/data/repositories/vendor_auth_repository.dart';

/// The app's current locale code (`'ar'`/`'en'`), for the `lang` header that
/// makes the backend resolve `name`/`city.name` to the language actually
/// shown in the app. Null (omitting the header, falling back to the
/// backend's own default locale) only in the unlikely case the locale
/// hasn't finished loading yet.
String? _currentLangCode(Ref ref) {
  return ref.watch(appLocalizationProvider).value?.appLocale?.languageCode;
}

/// Fetches the vendor's profile details (phone, city, ...) for the More >
/// Profile screens. Kept separate from `vendorProfileProvider`
/// (`features/auth/presentation/viewmodels/vendor_profile_provider.dart`,
/// used for app-startup session-restore gating) even though both ultimately
/// call the same `GET /vendor/profile` endpoint: that one only fetches once
/// at startup and has session-clearing side effects specific to that flow,
/// while this one always re-fetches with the current app locale's `lang`
/// header (and re-fetches again if the locale changes) and has no such
/// side effects — a 401 here is a genuine mid-session expiry, handled
/// exactly like every other authenticated call already does.
final vendorProfileDetailsProvider = FutureProvider.autoDispose<VendorSession>((
  ref,
) async {
  final lang = _currentLangCode(ref);
  final repository = VendorAuthRepository();
  ref.onDispose(repository.dispose);
  return repository.fetchProfileDetails(lang: lang);
});

/// Submits the edit-profile form's username/phone fields. A dedicated
/// notifier (rather than folding this into [VendorProfileLogoUploadNotifier])
/// so the Save button's loading state doesn't also spin while an unrelated
/// photo upload is in flight, and vice versa.
class VendorProfileSaveNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> save({required String name, String? phone}) async {
    state = const AsyncLoading<void>();

    state = await AsyncValue.guard(() async {
      final lang = ref
          .read(appLocalizationProvider)
          .value
          ?.appLocale
          ?.languageCode;
      final repository = VendorAuthRepository();
      try {
        await repository.updateProfile(
          name: name,
          nameLocale: lang ?? 'en',
          phone: phone,
          lang: lang,
        );
      } finally {
        repository.dispose();
      }
    });

    if (!state.hasError) {
      ref.invalidate(vendorProfileDetailsProvider);
    }
  }
}

final vendorProfileSaveProvider =
    AsyncNotifierProvider.autoDispose<VendorProfileSaveNotifier, void>(
      VendorProfileSaveNotifier.new,
    );

/// Uploads a newly picked avatar image.
class VendorProfileLogoUploadNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> upload(String imagePath) async {
    state = const AsyncLoading<void>();

    state = await AsyncValue.guard(() async {
      final lang = ref
          .read(appLocalizationProvider)
          .value
          ?.appLocale
          ?.languageCode;
      final repository = VendorAuthRepository();
      try {
        await repository.uploadLogo(imagePath: imagePath, lang: lang);
      } finally {
        repository.dispose();
      }
    });

    if (!state.hasError) {
      ref.invalidate(vendorProfileDetailsProvider);
    }
  }
}

final vendorProfileLogoUploadProvider =
    AsyncNotifierProvider.autoDispose<VendorProfileLogoUploadNotifier, void>(
      VendorProfileLogoUploadNotifier.new,
    );
