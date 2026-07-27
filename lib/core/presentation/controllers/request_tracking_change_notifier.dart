import 'package:flutter/foundation.dart';

/// Adds lifecycle-safe request tracking to [ChangeNotifier] controllers.
///
/// Controllers can call [beginTrackedRequest] before kicking off async work and
/// later ignore stale completions through [shouldIgnoreTrackedRequest].
mixin RequestTrackingChangeNotifier on ChangeNotifier {
  bool _isDisposed = false;
  int _requestGeneration = 0;

  @protected
  bool get isDisposed => _isDisposed;

  @protected
  int beginTrackedRequest() => ++_requestGeneration;

  @protected
  void invalidateTrackedRequests() {
    _requestGeneration++;
  }

  @protected
  bool shouldIgnoreTrackedRequest(int generation) {
    return _isDisposed || generation != _requestGeneration;
  }

  @protected
  void notifyListenersIfActive() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  @mustCallSuper
  void dispose() {
    if (_isDisposed) {
      return;
    }

    _isDisposed = true;
    invalidateTrackedRequests();
    super.dispose();
  }
}
