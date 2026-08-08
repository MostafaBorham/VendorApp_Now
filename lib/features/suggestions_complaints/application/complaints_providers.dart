import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/di/network_providers.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';

import '../data/repositories/vendor_complaints_repository_impl.dart';
import '../domain/usecases/complaints_use_cases.dart';

final complaintsRepositoryProvider = Provider<VendorComplaintsRepositoryImpl>((
  ref,
) {
  final repository = VendorComplaintsRepositoryImpl(
    client: ref.watch(httpClientProvider),
    localStorage: ref.watch(sessionStoreProvider),
    onSessionExpired: ref
        .watch(appSessionCoordinatorProvider)
        .handleSessionExpired,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final fetchVendorComplaintsPageUseCaseProvider =
    Provider<FetchVendorComplaintsPageUseCase>((ref) {
      return FetchVendorComplaintsPageUseCase(
        ref.watch(complaintsRepositoryProvider),
      );
    });

final submitVendorComplaintUseCaseProvider =
    Provider<SubmitVendorComplaintUseCase>((ref) {
      return SubmitVendorComplaintUseCase(
        ref.watch(complaintsRepositoryProvider),
      );
    });
