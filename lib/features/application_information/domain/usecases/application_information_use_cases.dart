import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

import '../repositories/application_information_repository.dart';
import '../entities/application_information.dart';

class FetchApplicationInformationUseCase {
  const FetchApplicationInformationUseCase(this._repository);

  final ApplicationInformationRepository _repository;

  Future<AppResult<ApplicationInformation>> call() {
    return guardAppResult(_repository.fetch);
  }
}

class PrefetchApplicationInformationUseCase {
  const PrefetchApplicationInformationUseCase(this._repository);

  final ApplicationInformationRepository _repository;

  Future<AppResult<void>> call() {
    return guardAppResult(_repository.prefetch);
  }
}
