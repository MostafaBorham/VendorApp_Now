import '../entities/legal_document_content.dart';

abstract interface class LegalContentRepository {
  Future<LegalDocumentContent> fetch();
  Future<void> prefetch();
}
