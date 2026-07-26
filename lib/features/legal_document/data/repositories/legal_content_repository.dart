import '../../domain/contracts/legal_content_repository.dart';
import '../../domain/exceptions/legal_content_exception.dart';
import '../datasources/application_information_remote_data_source.dart';
import '../datasources/legal_content_cache_data_source.dart';
import '../../domain/models/legal_document_content.dart';
import '../mappers/legal_document_content_payload_mapper.dart';

/// Fetches the vendor app's Privacy Policy and Terms & Conditions copy from
/// the backend's Application Information module.
///
/// Unlike `VendorOrdersRepository.fetchOrder`/`fetchTimeline` (which swallow
/// every failure and return null/empty, since those degrade a detail view
/// rather than blank the whole screen), this throws a classified
/// [LegalContentException] — this content IS the whole screen, so
/// [LegalDocumentScreen] needs to tell "you're offline" apart from "the
/// server rejected this" rather than show one generic message for both.
class LegalContentRepository implements LegalContentRepositoryContract {
  LegalContentRepository({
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
    } on LegalContentException catch (_) {
      // Falls back to cache for *any* failure kind, not just
      // network/server — showing slightly-stale legal text is strictly
      // better than showing none, and a persistent 4xx (e.g. a
      // scope-parameter typo shipped in a release) shouldn't leave a vendor
      // with cached content stuck seeing an error screen forever.
      final cachedContent = await _cache.read();
      if (cachedContent != null) {
        return cachedContent;
      }

      rethrow;
    }
  }

  /// Best-effort warm-up so the cache is populated as early as possible —
  /// ideally before the vendor ever opens Privacy Policy/Terms & Conditions.
  /// Every failure is swallowed: this exists purely to make the cache-based
  /// fallback in [fetch] more likely to have something to serve, not to
  /// surface errors of its own.
  @override
  Future<void> prefetch() async {
    try {
      await fetch();
    } catch (_) {
      // Intentionally ignored — see doc comment above.
    }
  }

  void dispose() {}
}
