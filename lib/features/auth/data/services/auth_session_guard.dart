import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/session/session_expiry_handler.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/repositories/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';

class AuthSessionGuard {
  const AuthSessionGuard({
    required this._sessionStore,
    required this._actorType,
    this._onSessionExpired,
  });

  final VendorSessionStore _sessionStore;
  final String _actorType;
  final SessionExpiryHandler? _onSessionExpired;

  Future<String> requireToken() async {
    final token = await readToken();
    if (token == null || token.isEmpty) {
      throw VendorAuthException.invalidCredentials();
    }
    return token;
  }

  Future<String?> readToken() {
    return _sessionStore.getClientToken();
  }

  Future<String?> readActorType() {
    return _sessionStore.getDashboardActorType();
  }

  Future<void> storeSession(String token) {
    return _sessionStore.storeDashboardSession(
      token: token,
      actorType: _actorType,
    );
  }

  Future<void> clearSession() {
    return _sessionStore.deleteDashboardSession();
  }

  Future<void> expireSession() async {
    final onSessionExpired = _onSessionExpired;
    if (onSessionExpired != null) {
      await onSessionExpired();
      return;
    }

    await clearSession();
    SessionExpiryBus.notifyExpired();
  }

  Future<bool> expireIfUnauthorized(int statusCode) async {
    if (statusCode != 401) {
      return false;
    }

    await expireSession();
    return true;
  }
}
