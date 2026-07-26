import '../domain/contracts/vendor_complaints_repository.dart';
import '../domain/models/vendor_complaints_page.dart';

class ComplaintsService {
  const ComplaintsService(this._repository);

  final VendorComplaintsRepositoryContract _repository;

  Future<VendorComplaintsPage> fetchMySubmissionsPage({
    required int page,
    int perPage = 20,
  }) {
    return _repository.fetchMySubmissionsPage(page: page, perPage: perPage);
  }

  Future<void> submit({
    required String name,
    required String phone,
    required String email,
    required String type,
    required String message,
  }) {
    return _repository.submit(
      name: name,
      phone: phone,
      email: email,
      type: type,
      message: message,
    );
  }
}
