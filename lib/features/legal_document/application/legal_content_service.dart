import '../domain/contracts/legal_content_repository.dart';
import '../domain/models/legal_document_content.dart';

class LegalContentService {
  const LegalContentService(this._repository);

  final LegalContentRepositoryContract _repository;

  Future<LegalDocumentContent> fetch() {
    return _repository.fetch();
  }

  Future<void> prefetch() {
    return _repository.prefetch();
  }
}
