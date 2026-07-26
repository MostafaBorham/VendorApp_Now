import '../failures/app_failure.dart';

sealed class AppResult<T> {
  const AppResult();

  bool get isSuccess;
  T? get dataOrNull;
  AppFailure? get failureOrNull;

  R when<R>({
    required R Function(T data) success,
    required R Function(AppFailure failure) failure,
  });
}

final class AppSuccess<T> extends AppResult<T> {
  const AppSuccess(this.data);

  final T data;

  @override
  bool get isSuccess => true;

  @override
  T get dataOrNull => data;

  @override
  AppFailure? get failureOrNull => null;

  @override
  R when<R>({
    required R Function(T data) success,
    required R Function(AppFailure failure) failure,
  }) {
    return success(data);
  }
}

final class AppFailureResult<T> extends AppResult<T> {
  const AppFailureResult(this.failure);

  final AppFailure failure;

  @override
  bool get isSuccess => false;

  @override
  T? get dataOrNull => null;

  @override
  AppFailure get failureOrNull => failure;

  @override
  R when<R>({
    required R Function(T data) success,
    required R Function(AppFailure failure) failure,
  }) {
    return failure(this.failure);
  }
}

Future<AppResult<T>> guardAppResult<T>(Future<T> Function() action) async {
  try {
    return AppSuccess<T>(await action());
  } catch (error) {
    return AppFailureResult<T>(mapToAppFailure(error));
  }
}
