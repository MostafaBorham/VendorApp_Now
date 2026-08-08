import 'package:nowdelivery_vendor_app/core/session/vendor_session_guard.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/repositories/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/exceptions/vendor_support_tickets_exception.dart';

class SupportTicketsSessionGuardAdapter {
  const SupportTicketsSessionGuardAdapter({
    required this.sessionStore,
    required this.onSessionExpired,
  });

  final VendorSessionStore sessionStore;
  final Future<void> Function()? onSessionExpired;

  VendorSessionGuard get _sessionGuard => VendorSessionGuard(
    sessionStore: sessionStore,
    onSessionExpired: onSessionExpired,
  );

  Future<String> requireToken() {
    return _sessionGuard.requireToken(const VendorSupportTicketsException());
  }

  Future<void> handleUnauthorizedStatus(int statusCode) async {
    if (statusCode != 401) {
      return;
    }

    await _sessionGuard.notifySessionExpired();
    throw const VendorSupportTicketsException(null, 401);
  }

  Future<T> guardDownload<T>(Future<T> Function(String token) action) async {
    final token = await requireToken();

    try {
      return await action(token);
    } on VendorSupportTicketsException catch (error) {
      if (error.statusCode == 401) {
        await _sessionGuard.notifySessionExpired();
      }
      rethrow;
    }
  }
}
