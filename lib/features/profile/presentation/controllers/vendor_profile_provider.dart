import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/presentation/providers/async_command_notifier.dart';

import 'package:nowdelivery_vendor_app/features/profile/di/profile_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/controllers/vendor_profile_provider.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';
import '../../../../core/l10n/local.dart';

String? _currentLangCode(Ref ref) {
  return ref.watch(appLocalizationProvider).value?.languageCode;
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

class VendorProfileSaveNotifier extends AsyncCommandNotifier {
  Future<void> save({
    required String nameEn,
    required String nameAr,
    String? phone,
  }) async {
    final lang = ref.read(appLocalizationProvider).value?.languageCode;
    final nameTranslations = <String, String>{
      if (nameEn.trim().isNotEmpty) 'en': nameEn.trim(),
      if (nameAr.trim().isNotEmpty) 'ar': nameAr.trim(),
    };
    await executeCommand(
      () => ref
          .read(updateVendorProfileUseCaseProvider)
          .call(
            nameTranslations: nameTranslations,
            phone: phone == null ? null : SaudiPhoneNumber.parse(phone),
            lang: lang,
          ),
      onSuccess: () => _invalidateVendorProfileSnapshots(ref),
    );
  }
}

final vendorProfileSaveProvider =
    AsyncNotifierProvider.autoDispose<VendorProfileSaveNotifier, void>(
      VendorProfileSaveNotifier.new,
    );

class VendorProfileLogoUploadNotifier extends AsyncCommandNotifier {
  Future<void> upload(String imagePath) async {
    final lang = ref.read(appLocalizationProvider).value?.languageCode;
    await executeCommand(
      () => ref
          .read(uploadVendorLogoUseCaseProvider)
          .call(imagePath: imagePath, lang: lang),
      onSuccess: () => _invalidateVendorProfileSnapshots(ref),
    );
  }
}

final vendorProfileLogoUploadProvider =
    AsyncNotifierProvider.autoDispose<VendorProfileLogoUploadNotifier, void>(
      VendorProfileLogoUploadNotifier.new,
    );
