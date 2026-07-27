import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';

class OptimisticMutationResult<T> {
  const OptimisticMutationResult._({
    this.data,
    this.failure,
    this.unexpectedError,
  });

  const OptimisticMutationResult.success(T data) : this._(data: data);

  const OptimisticMutationResult.failure(AppFailure failure)
    : this._(failure: failure);

  const OptimisticMutationResult.unexpected(Object error)
    : this._(failure: const UnknownFailure(), unexpectedError: error);

  final T? data;
  final AppFailure? failure;
  final Object? unexpectedError;

  bool get isSuccess => data != null;
}

Future<OptimisticMutationResult<T>> runOptimisticMutation<T>({
  required void Function() applyOptimistic,
  required Future<T> Function() action,
  required bool Function() isActive,
  required void Function(T data) commit,
  required void Function() rollback,
  void Function(Object error, StackTrace stack)? onUnexpectedError,
}) async {
  applyOptimistic();

  try {
    final data = await action();
    if (isActive()) {
      commit(data);
    }
    return OptimisticMutationResult.success(data);
  } on AppFailure catch (failure) {
    if (isActive()) {
      rollback();
    }
    return OptimisticMutationResult.failure(failure);
  } catch (error, stack) {
    onUnexpectedError?.call(error, stack);
    if (isActive()) {
      rollback();
    }
    return OptimisticMutationResult.unexpected(error);
  }
}
