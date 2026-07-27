import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

import 'auth_action_executor.dart';

class AuthAsyncActionController {
  final ValueNotifier<bool> isSubmittingNotifier = ValueNotifier(false);
  final ValueNotifier<String?> errorMessageNotifier = ValueNotifier(null);

  bool get isSubmitting => isSubmittingNotifier.value;

  void clearError() {
    if (errorMessageNotifier.value != null) {
      errorMessageNotifier.value = null;
    }
  }

  Future<bool> run({
    required Future<AppResult<void>> Function() action,
    required bool Function() isMounted,
    required String Function(Object error) mapError,
    required FutureOr<void> Function() onSuccess,
  }) async {
    return _runInternal<void>(
      action: action,
      isMounted: isMounted,
      mapError: mapError,
      requireData: false,
      onSuccess: (_) => onSuccess(),
    );
  }

  Future<bool> runWithData<T>({
    required Future<AppResult<T>> Function() action,
    required bool Function() isMounted,
    required String Function(Object error) mapError,
    required FutureOr<void> Function(T data) onSuccess,
  }) async {
    return _runInternal<T>(
      action: action,
      isMounted: isMounted,
      mapError: mapError,
      requireData: true,
      onSuccess: (data) => onSuccess(data as T),
    );
  }

  Future<bool> _runInternal<T>({
    required Future<AppResult<T>> Function() action,
    required bool Function() isMounted,
    required String Function(Object error) mapError,
    required bool requireData,
    required FutureOr<void> Function(T? data) onSuccess,
  }) async {
    if (isSubmitting) {
      return false;
    }

    isSubmittingNotifier.value = true;
    errorMessageNotifier.value = null;

    try {
      final outcome = await AuthActionExecutor.execute<T>(
        action: action,
        requireData: requireData,
      );
      if (!outcome.isSuccess) {
        if (isMounted()) {
          errorMessageNotifier.value = mapError(
            outcome.failure ?? const UnknownFailure(),
          );
        }
        return false;
      }

      if (!isMounted()) {
        return false;
      }

      await onSuccess(outcome.data);
      return true;
    } finally {
      if (isMounted()) {
        isSubmittingNotifier.value = false;
      }
    }
  }

  void dispose() {
    isSubmittingNotifier.dispose();
    errorMessageNotifier.dispose();
  }
}
