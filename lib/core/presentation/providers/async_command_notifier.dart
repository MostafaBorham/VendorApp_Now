import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
