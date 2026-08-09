import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/di/network_providers.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';

import '../data/repositories/vendor_products_repository_impl.dart';
import '../domain/usecases/products_use_cases.dart';

final productsRepositoryProvider = Provider<VendorProductsRepositoryImpl>((ref) {
  final repository = VendorProductsRepositoryImpl(
    client: ref.watch(httpClientProvider),
    localStorage: ref.watch(sessionStoreProvider),
    onSessionExpired: ref
        .watch(appSessionCoordinatorProvider)
        .handleSessionExpired,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final fetchVendorProductsUseCaseProvider = Provider<FetchVendorProductsUseCase>(
  (ref) {
    return FetchVendorProductsUseCase(ref.watch(productsRepositoryProvider));
  },
);

final setProductAvailabilityUseCaseProvider =
    Provider<SetProductAvailabilityUseCase>((ref) {
      return SetProductAvailabilityUseCase(
        ref.watch(productsRepositoryProvider),
      );
    });
