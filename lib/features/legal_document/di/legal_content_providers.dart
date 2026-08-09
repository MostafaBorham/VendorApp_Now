import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/di/network_providers.dart';

import '../data/datasources/application_information_remote_data_source.dart';
import '../data/datasources/legal_content_cache_data_source.dart';
import '../data/repositories/legal_content_repository_impl.dart';
import '../domain/usecases/legal_content_use_cases.dart';

final legalContentRemoteDataSourceProvider =
    Provider<ApplicationInformationRemoteDataSource>((ref) {
      final remote = ApplicationInformationRemoteDataSource(
        client: ref.watch(httpClientProvider),
      );
      ref.onDispose(remote.dispose);
      return remote;
    });

final legalContentCacheDataSourceProvider =
    Provider<LegalContentCacheDataSource>((ref) {
      return LegalContentCacheDataSource();
    });

final legalContentRepositoryProvider = Provider<LegalContentRepositoryImpl>((ref) {
  final repository = LegalContentRepositoryImpl(
    remote: ref.watch(legalContentRemoteDataSourceProvider),
    cache: ref.watch(legalContentCacheDataSourceProvider),
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final fetchLegalContentUseCaseProvider = Provider<FetchLegalContentUseCase>((
  ref,
) {
  return FetchLegalContentUseCase(ref.watch(legalContentRepositoryProvider));
});

final prefetchLegalContentUseCaseProvider =
    Provider<PrefetchLegalContentUseCase>((ref) {
      return PrefetchLegalContentUseCase(
        ref.watch(legalContentRepositoryProvider),
      );
    });
