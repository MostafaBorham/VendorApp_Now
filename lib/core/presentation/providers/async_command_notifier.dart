import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

abstract class AsyncCommandNotifier extends AsyncNotifier<void> {
  // Synchronous on purpose: a command has nothing to load, so it must start in
  // AsyncData rather than passing through AsyncLoading. An async build() makes
  // every first read emit loading -> data, which listeners watching for "a
  // command finished" cannot tell apart from a real completion.
  @override
  void build() {}

  @protected
  Future<void> executeCommand(
    Future<AppResult<void>> Function() request, {
    void Function()? onSuccess,
  }) async {
    state = const AsyncLoading<void>();

    final AppResult<void> result;
    try {
      result = await request();
    } catch (error, stack) {
      // The closure can throw before it ever returns a Future — value objects
      // parsed in its argument list do exactly that. Left unhandled, the throw
      // escapes as an unhandled async error and the command stays in
      // AsyncLoading forever (spinner never stops, PopScope never unblocks).
      if (ref.mounted) {
        state = AsyncValue.error(mapToAppFailure(error), stack);
      }
      return;
    }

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
