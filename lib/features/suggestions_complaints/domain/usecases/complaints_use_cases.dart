import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

import '../../application/complaints_queries.dart';
import '../contracts/vendor_complaints_repository.dart';
import '../models/vendor_complaints_page.dart';

class FetchVendorComplaintsPageUseCase {
  const FetchVendorComplaintsPageUseCase(this._repository);

  final VendorComplaintsRepositoryContract _repository;

  Future<AppResult<VendorComplaintsPage>> call(
    FetchVendorComplaintsPageQuery query,
  ) {
    return guardAppResult(
      () => _repository.fetchMySubmissionsPage(
        page: query.page,
        perPage: query.perPage,
      ),
    );
  }
}

class SubmitVendorComplaintUseCase {
  const SubmitVendorComplaintUseCase(this._repository);

  final VendorComplaintsRepositoryContract _repository;

  Future<AppResult<void>> call(SubmitVendorComplaintCommand command) {
    return guardAppResult(
      () => _repository.submit(
        name: command.name,
        phone: command.phone.value,
        email: command.email.value,
        type: command.type,
        message: command.message,
      ),
    );
  }
}
