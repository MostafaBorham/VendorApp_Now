// ignore_for_file: prefer_initializing_formals

import 'package:nowdelivery_vendor_app/features/auth/domain/contracts/vendor_session_store.dart';

class OrderImageAccessService {
  const OrderImageAccessService({required VendorSessionStore sessionStore})
    : _sessionStore = sessionStore;

  final VendorSessionStore _sessionStore;

  Future<Map<String, String>?> resolveHeaders() async {
    final token = await _sessionStore.getClientToken();
    if (token == null || token.trim().isEmpty) {
      return null;
    }
    return {'Authorization': 'Bearer ${token.trim()}'};
  }
}
