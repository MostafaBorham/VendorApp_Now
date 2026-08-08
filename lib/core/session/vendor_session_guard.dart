import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/repositories/vendor_session_store.dart';

import 'session_expiry_handler.dart';

class VendorSessionGuard {
  const VendorSessionGuard({
    required this._sessionStore,
    this._onSessionExpired,
  });

  final VendorSessionStore _sessionStore;
  final SessionExpiryHandler? _onSessionExpired;

  Future<String> requireToken(Object exception) async {
    final token = await _sessionStore.getClientToken();
    if (token == null || token.isEmpty) {
      throw exception;
    }
    return token;
  }

  Future<void> notifySessionExpired() async {
    final onSessionExpired = _onSessionExpired;
    if (onSessionExpired != null) {
      await onSessionExpired();
      return;
    }

    SessionExpiryBus.notifyExpired();
  }
}
