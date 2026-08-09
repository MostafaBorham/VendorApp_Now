import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';
import 'package:nowdelivery_vendor_app/features/application_information/di/application_information_providers.dart';

import '../../domain/entities/application_information.dart';

const Duration applicationInformationCacheTtl = Duration(minutes: 5);

final applicationInformationProvider =
    FutureProvider.autoDispose<ApplicationInformation>((ref) async {
      final keepAliveLink = ref.keepAlive();
      final expiryTimer = Timer(
        applicationInformationCacheTtl,
        keepAliveLink.close,
      );
      ref.onDispose(expiryTimer.cancel);

      final result = await ref
          .watch(fetchApplicationInformationUseCaseProvider)
          .call();
      return result.asFuture();
    });

Future<void> refreshApplicationInformation(WidgetRef ref) async {
  ref.invalidate(applicationInformationProvider);
  try {
    await ref.read(applicationInformationProvider.future);
  } catch (_) {
    // Handled by the AsyncValue.error branch in build().
  }
}
