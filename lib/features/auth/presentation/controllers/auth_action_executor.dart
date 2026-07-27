import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

class AuthActionOutcome<T> {
  const AuthActionOutcome._({this.data, this.failure});

  const AuthActionOutcome.success([T? data]) : this._(data: data);

  const AuthActionOutcome.failure(AppFailure failure)
    : this._(failure: failure);

  final T? data;
  final AppFailure? failure;

  bool get isSuccess => failure == null;
}

class AuthActionExecutor {
  const AuthActionExecutor._();

  static Future<AuthActionOutcome<T>> execute<T>({
    required Future<AppResult<T>> Function() action,
    AppFailure Function(AppFailure failure)? normalizeFailure,
    bool requireData = true,
  }) async {
    AppFailure normalize(AppFailure failure) {
      return normalizeFailure?.call(failure) ?? failure;
    }

    try {
      final result = await action();
      if (!result.isSuccess) {
        return AuthActionOutcome.failure(
          normalize(result.failureOrNull ?? const UnknownFailure()),
        );
      }

      final data = result.dataOrNull;
      if (requireData && data == null) {
        return AuthActionOutcome.failure(normalize(const UnknownFailure()));
      }

      return AuthActionOutcome.success(data);
    } catch (error) {
      return AuthActionOutcome.failure(normalize(mapToAppFailure(error)));
    }
  }
}
