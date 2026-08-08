import '../../domain/repositories/legal_content_repository.dart';
import '../../domain/exceptions/legal_content_exception.dart';
import '../datasources/application_information_remote_data_source.dart';
import '../datasources/legal_content_cache_data_source.dart';
import '../../domain/entities/legal_document_content.dart';
import '../mappers/legal_document_content_payload_mapper.dart';

class LegalContentRepositoryImpl implements LegalContentRepository {
  LegalContentRepositoryImpl({
    ApplicationInformationRemoteDataSource? remote,
    LegalContentCacheDataSource? cache,
  }) : _remote = remote ?? ApplicationInformationRemoteDataSource(),
       _cache = cache ?? LegalContentCacheDataSource();

  final ApplicationInformationRemoteDataSource _remote;
  final LegalContentCacheDataSource _cache;

  @override
  Future<LegalDocumentContent> fetch() async {
    try {
      final response = await _remote.fetchVendorInformation();

      if (!response.isSuccess) {
        throw LegalContentException(response.statusCode);
      }

      final data = response.body['data'];
      if (data is! Map<String, dynamic>) {
        throw const LegalContentException();
      }

      final content = LegalDocumentContentPayloadMapper.fromMap(data);
      await _cache.write(content);
      return content;
    } on LegalContentException catch (error) {
      if (!error.isNetworkFailure) {
        rethrow;
      }

      final cachedContent = await _cache.read();
      if (cachedContent != null) {
        return cachedContent;
      }

      rethrow;
    }
  }

  @override
  Future<void> prefetch() async {
    try {
      await fetch();
    } catch (_) {}
  }

  void dispose() {}
}
