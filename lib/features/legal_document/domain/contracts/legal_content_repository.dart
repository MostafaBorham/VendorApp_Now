import '../models/legal_document_content.dart';

abstract interface class LegalContentRepositoryContract {
  Future<LegalDocumentContent> fetch();
  Future<void> prefetch();
}
