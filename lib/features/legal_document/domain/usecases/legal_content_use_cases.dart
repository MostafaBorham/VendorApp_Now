import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

import '../contracts/legal_content_repository.dart';
import '../../domain/models/legal_document_content.dart';

class FetchLegalContentUseCase {
  const FetchLegalContentUseCase(this._repository);

  final LegalContentRepositoryContract _repository;

  Future<AppResult<LegalDocumentContent>> call() {
    return guardAppResult(_repository.fetch);
  }
}

class PrefetchLegalContentUseCase {
  const PrefetchLegalContentUseCase(this._repository);

  final LegalContentRepositoryContract _repository;

  Future<AppResult<void>> call() {
    return guardAppResult(_repository.prefetch);
  }
}
