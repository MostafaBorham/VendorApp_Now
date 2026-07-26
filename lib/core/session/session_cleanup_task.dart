abstract interface class SessionCleanupTask {
  String get debugLabel;

  Future<void> clear();
}
