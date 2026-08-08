import '../entities/vendor_complaints_page.dart';

abstract interface class VendorComplaintsRepository {
  Future<VendorComplaintsPage> fetchMySubmissionsPage({
    required int page,
    int perPage = 20,
  });

  Future<void> submit({
    required String name,
    required String phone,
    required String email,
    required String type,
    required String message,
  });
}
