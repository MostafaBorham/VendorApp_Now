import 'package:flutter/foundation.dart';

abstract final class CrashReporter {
  static void recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) {
    if (!kReleaseMode) {
      debugPrint(
        '[CrashReporter]${fatal ? ' FATAL' : ''}'
        '${reason != null ? ' ($reason)' : ''}: $error\n$stack',
      );
    }
  }
}
