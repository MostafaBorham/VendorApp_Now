import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/di/network_providers.dart';

import '../data/datasources/application_information_remote_data_source.dart';
import '../data/datasources/application_information_cache_data_source.dart';
import '../data/repositories/application_information_repository_impl.dart';
import '../domain/usecases/application_information_use_cases.dart';

final applicationInformationRemoteDataSourceProvider =
    Provider<ApplicationInformationRemoteDataSource>((ref) {
      final remote = ApplicationInformationRemoteDataSource(
        client: ref.watch(httpClientProvider),
      );
      ref.onDispose(remote.dispose);
      return remote;
    });

final applicationInformationCacheDataSourceProvider =
    Provider<ApplicationInformationCacheDataSource>((ref) {
      return ApplicationInformationCacheDataSource();
    });

final applicationInformationRepositoryProvider =
    Provider<ApplicationInformationRepositoryImpl>((ref) {
      return ApplicationInformationRepositoryImpl(
        remote: ref.watch(applicationInformationRemoteDataSourceProvider),
        cache: ref.watch(applicationInformationCacheDataSourceProvider),
      );
    });

final fetchApplicationInformationUseCaseProvider =
    Provider<FetchApplicationInformationUseCase>((ref) {
      return FetchApplicationInformationUseCase(
        ref.watch(applicationInformationRepositoryProvider),
      );
    });

final prefetchApplicationInformationUseCaseProvider =
    Provider<PrefetchApplicationInformationUseCase>((ref) {
      return PrefetchApplicationInformationUseCase(
        ref.watch(applicationInformationRepositoryProvider),
      );
    });
