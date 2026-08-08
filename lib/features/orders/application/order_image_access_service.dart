import 'package:nowdelivery_vendor_app/features/auth/domain/repositories/vendor_session_store.dart';

class OrderImageAccessService {
  const OrderImageAccessService({required this.sessionStore});

  final VendorSessionStore sessionStore;

  Future<Map<String, String>?> resolveHeaders() async {
    final token = await sessionStore.getClientToken();
    if (token == null || token.trim().isEmpty) {
      return null;
    }
    return {'Authorization': 'Bearer ${token.trim()}'};
  }
}
