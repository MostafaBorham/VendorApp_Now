import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';

import '../../domain/models/vendor_session.dart';

final vendorProfileProvider = FutureProvider.autoDispose<VendorSession?>((
  ref,
) async {
  final result = await ref.watch(restoreVendorSessionUseCaseProvider).call();
  return result.asFuture();
});
