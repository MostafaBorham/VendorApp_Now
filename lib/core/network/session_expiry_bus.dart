import 'package:flutter/foundation.dart';

/// Compatibility shim kept for tests and any remaining legacy callers.
///
/// Production session-expiry handling now runs through the app-level
/// session coordinator instead of a global notifier listener in `main.dart`.
abstract final class SessionExpiryBus {
  static final ValueNotifier<int> ticks = ValueNotifier<int>(0);

  static void notifyExpired() {
    ticks.value++;
  }

  static void reset() {
    ticks.value = 0;
  }
}
