import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/application_information_remote_data_source.dart';
import '../../data/datasources/legal_content_cache_data_source.dart';
import '../../data/models/legal_document_content.dart';
import '../../data/repositories/legal_content_repository.dart';

/// Fetches the vendor app's Privacy Policy / Terms & Conditions copy once,
/// shared by both [LegalDocumentScreen] instances so navigating from one to
/// the other doesn't re-fetch. A failed fetch surfaces as this provider's
/// `AsyncError` (carrying a `LegalContentException`) rather than a null
/// value, so the screen can classify and message the failure instead of
/// treating every failure the same way.
final legalContentRemoteDataSourceProvider =
    Provider.autoDispose<ApplicationInformationRemoteDataSource>((ref) {
      final remote = ApplicationInformationRemoteDataSource();
      ref.onDispose(remote.dispose);
      return remote;
    });

final legalContentCacheDataSourceProvider =
    Provider<LegalContentCacheDataSource>((ref) {
      return LegalContentCacheDataSource();
    });

final legalContentRepositoryProvider =
    Provider.autoDispose<LegalContentRepository>((ref) {
      final repository = LegalContentRepository(
        remote: ref.watch(legalContentRemoteDataSourceProvider),
        cache: ref.watch(legalContentCacheDataSourceProvider),
      );
  ref.onDispose(repository.dispose);
      return repository;
    });

final legalContentProvider = FutureProvider.autoDispose<LegalDocumentContent>((
  ref,
) async {
  return ref.watch(legalContentRepositoryProvider).fetch();
});
