import 'app_result.dart';

extension AppResultAsyncX<T> on AppResult<T> {
  Future<T> asFuture() {
    return when(
      success: Future<T>.value,
      failure: (failure) => Future<T>.error(failure, StackTrace.current),
    );
  }
}
