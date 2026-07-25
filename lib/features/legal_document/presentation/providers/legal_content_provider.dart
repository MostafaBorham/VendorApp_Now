import 'dart:async';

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

/// How long a successful fetch is kept alive with no listeners before the
/// provider is allowed to dispose — so navigating away from FAQ/Privacy/Terms
/// and back within this window (e.g. More -> FAQ -> back -> Privacy) reuses
/// the same content instead of re-fetching from the network every time.
const Duration legalContentCacheTtl = Duration(minutes: 5);

final legalContentProvider = FutureProvider.autoDispose<LegalDocumentContent>((
  ref,
) async {
  final keepAliveLink = ref.keepAlive();
  final expiryTimer = Timer(legalContentCacheTtl, keepAliveLink.close);
  ref.onDispose(expiryTimer.cancel);

  return ref.watch(legalContentRepositoryProvider).fetch();
});

/// Re-fetches [legalContentProvider], shared between the initial-load retry
/// button and pull-to-refresh on both `LegalDocumentScreen` and `FaqScreen` —
/// both read this exact same provider, so there is only ever one fetch/cache
/// flow to keep in sync, not two similar ones.
///
/// Waits for the new fetch so a `RefreshIndicator`'s spinner stays up until
/// it actually resolves, rather than dismissing immediately. A failure here
/// just means the error state takes over on rebuild via the provider's own
/// `AsyncValue.error` — nothing further to do with it here.
Future<void> refreshLegalContent(WidgetRef ref) async {
  ref.invalidate(legalContentProvider);
  try {
    await ref.read(legalContentProvider.future);
  } catch (_) {
    // Handled by the AsyncValue.error branch in build().
  }
}
