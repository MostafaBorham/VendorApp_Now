import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/viewmodels/vendor_profile_provider.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/models/vendor_session.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';
import '../../../../core/l10n/local.dart';

String? _currentLangCode(Ref ref) {
  return ref.watch(appLocalizationProvider).value?.appLocale?.languageCode;
}

final vendorProfileDetailsProvider = FutureProvider.autoDispose<VendorSession>((
  ref,
) async {
  final lang = _currentLangCode(ref);
  final result = await ref
      .watch(fetchVendorProfileDetailsUseCaseProvider)
      .call(lang: lang);
  return result.asFuture();
});

void _invalidateVendorProfileSnapshots(Ref ref) {
  ref
    ..invalidate(vendorProfileDetailsProvider)
    ..invalidate(vendorProfileProvider);
}

class VendorProfileSaveNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> save({required String name, String? phone}) async {
    state = const AsyncLoading<void>();

    final lang = ref
        .read(appLocalizationProvider)
        .value
        ?.appLocale
        ?.languageCode;
    final result = await ref
        .read(updateVendorProfileUseCaseProvider)
        .call(
          name: name,
          nameLocale: lang ?? 'en',
          phone: phone == null ? null : SaudiPhoneNumber.parse(phone),
          lang: lang,
        );

    if (!ref.mounted) {
      return;
    }

    state = result.when(
      success: (_) => const AsyncData(null),
      failure: (failure) => AsyncValue.error(failure, StackTrace.current),
    );

    if (!state.hasError) {
      _invalidateVendorProfileSnapshots(ref);
    }
  }
}

final vendorProfileSaveProvider =
    AsyncNotifierProvider.autoDispose<VendorProfileSaveNotifier, void>(
      VendorProfileSaveNotifier.new,
    );

class VendorProfileLogoUploadNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> upload(String imagePath) async {
    state = const AsyncLoading<void>();

    final lang = ref
        .read(appLocalizationProvider)
        .value
        ?.appLocale
        ?.languageCode;
    final result = await ref
        .read(uploadVendorLogoUseCaseProvider)
        .call(imagePath: imagePath, lang: lang);

    if (!ref.mounted) {
      return;
    }

    state = result.when(
      success: (_) => const AsyncData(null),
      failure: (failure) => AsyncValue.error(failure, StackTrace.current),
    );

    if (!state.hasError) {
      _invalidateVendorProfileSnapshots(ref);
    }
  }
}

final vendorProfileLogoUploadProvider =
    AsyncNotifierProvider.autoDispose<VendorProfileLogoUploadNotifier, void>(
      VendorProfileLogoUploadNotifier.new,
    );
