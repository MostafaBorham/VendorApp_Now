import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StaleAsyncRequestException implements Exception {
  const StaleAsyncRequestException();
}

mixin StaleSafeAsyncNotifier<T> on AsyncNotifier<T> {
  int _requestGeneration = 0;

  @protected
  int beginAsyncRequest() => ++_requestGeneration;

  @protected
  bool isActiveAsyncRequest(int generation) {
    return ref.mounted && generation == _requestGeneration;
  }

  @protected
  void throwIfStaleAsyncRequest(int generation) {
    if (!isActiveAsyncRequest(generation)) {
      throw const StaleAsyncRequestException();
    }
  }
}
