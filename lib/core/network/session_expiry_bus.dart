import 'package:flutter/foundation.dart';

/// Fires whenever an authenticated API call comes back 401 for a token that
/// was previously considered valid, so the app shell can force a redirect to
/// the login screen no matter which screen triggered the call.
///
/// A bare [ValueNotifier] rather than a Riverpod provider: [VendorAuthRepository]
/// instances are plain Dart objects created ad-hoc across many screens (not
/// resolved through the provider tree), so they need a way to signal "this
/// vendor's session just expired" without a BuildContext or WidgetRef.
abstract final class SessionExpiryBus {
  static final ValueNotifier<int> _ticks = ValueNotifier<int>(0);

  static ValueListenable<int> get ticks => _ticks;

  static void notifyExpired() => _ticks.value++;
}
