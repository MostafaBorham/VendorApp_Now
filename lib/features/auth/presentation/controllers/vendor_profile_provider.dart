import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';

import '../../domain/entities/vendor_session.dart';

final vendorProfileProvider = FutureProvider.autoDispose<VendorSession?>((
  ref,
) async {
  final result = await ref
      .watch(restoreVendorSessionUseCaseProvider)
      .call()
      .timeout(
        const Duration(seconds: 6),
        onTimeout: () {
          CrashReporter.recordError(
            TimeoutException('restoreSession timed out during app startup'),
            StackTrace.current,
            reason: 'vendorProfileProvider: restoreSession timeout fallback',
          );
          return const AppSuccess<VendorSession?>(null);
        },
      );
  return result.asFuture();
});
