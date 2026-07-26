import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';

import 'session_cleanup_task.dart';

class SessionCleanupService {
  const SessionCleanupService({required List<SessionCleanupTask> cleanupTasks})
    : _cleanupTasks = cleanupTasks;

  final List<SessionCleanupTask> _cleanupTasks;

  Future<void> clear() async {
    for (final task in _cleanupTasks) {
      try {
        await task.clear();
      } catch (error, stack) {
        CrashReporter.recordError(
          error,
          stack,
          reason: 'SessionCleanupService.clear: ${task.debugLabel}',
        );
      }
    }
  }
}
