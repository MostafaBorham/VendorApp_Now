import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

abstract class AsyncCommandNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  @protected
  Future<void> executeCommand(
    Future<AppResult<void>> Function() request, {
    void Function()? onSuccess,
  }) async {
    state = const AsyncLoading<void>();

    final result = await request();
    if (!ref.mounted) {
      return;
    }

    state = result.when(
      success: (_) => const AsyncData(null),
      failure: (failure) => AsyncValue.error(failure, StackTrace.current),
    );

    if (!state.hasError) {
      onSuccess?.call();
    }
  }
}
