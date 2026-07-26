import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/di/network_providers.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';

import '../data/repositories/vendor_complaints_repository.dart';
import '../domain/usecases/complaints_use_cases.dart';
import 'complaints_service.dart';

final complaintsRepositoryProvider = Provider<VendorComplaintsRepository>((
  ref,
) {
  final repository = VendorComplaintsRepository(
    client: ref.watch(httpClientProvider),
    localStorage: ref.watch(sessionStoreProvider),
    onSessionExpired: ref
        .watch(appSessionCoordinatorProvider)
        .handleSessionExpired,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final complaintsServiceProvider = Provider<ComplaintsService>((ref) {
  return ComplaintsService(ref.watch(complaintsRepositoryProvider));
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
