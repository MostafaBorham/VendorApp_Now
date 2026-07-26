import '../domain/contracts/vendor_auth_repository.dart';

class VendorStoreStatusService {
  const VendorStoreStatusService(this._repository);

  final VendorAuthRepositoryContract _repository;

  Future<void> updateStoreStatus(bool isOpen) {
    return _repository.updateStoreStatus(isOpen);
  }
}
