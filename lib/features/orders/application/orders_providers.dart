import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/di/network_providers.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';

import 'order_image_access_service.dart';
import '../data/repositories/vendor_orders_repository.dart';
import '../domain/usecases/orders_use_cases.dart';
import 'orders_service.dart';

final ordersRepositoryProvider = Provider<VendorOrdersRepository>((ref) {
  final repository = VendorOrdersRepository(
    client: ref.watch(httpClientProvider),
    localStorage: ref.watch(sessionStoreProvider),
    onSessionExpired: ref
        .watch(appSessionCoordinatorProvider)
        .handleSessionExpired,
  );
  ref.onDispose(repository.dispose);
  return repository;
});

final ordersServiceProvider = Provider<OrdersService>((ref) {
  return OrdersService(ref.watch(ordersRepositoryProvider));
});

final orderImageAccessServiceProvider = Provider<OrderImageAccessService>((
  ref,
) {
  return OrderImageAccessService(sessionStore: ref.watch(sessionStoreProvider));
});

final orderImageHeadersProvider = FutureProvider<Map<String, String>?>((
  ref,
) async {
  return ref.watch(orderImageAccessServiceProvider).resolveHeaders();
});

final fetchPendingOrdersUseCaseProvider = Provider<FetchPendingOrdersUseCase>((
  ref,
) {
  return FetchPendingOrdersUseCase(ref.watch(ordersRepositoryProvider));
});

final fetchInProgressOrdersUseCaseProvider =
    Provider<FetchInProgressOrdersUseCase>((ref) {
      return FetchInProgressOrdersUseCase(ref.watch(ordersRepositoryProvider));
    });

final fetchOrdersLogPageUseCaseProvider = Provider<FetchOrdersLogPageUseCase>((
  ref,
) {
  return FetchOrdersLogPageUseCase(ref.watch(ordersRepositoryProvider));
});

final fetchOrderUseCaseProvider = Provider<FetchOrderUseCase>((ref) {
  return FetchOrderUseCase(ref.watch(ordersRepositoryProvider));
});

final fetchOrderTimelineUseCaseProvider = Provider<FetchOrderTimelineUseCase>((
  ref,
) {
  return FetchOrderTimelineUseCase(ref.watch(ordersRepositoryProvider));
});

final acceptOrderUseCaseProvider = Provider<AcceptOrderUseCase>((ref) {
  return AcceptOrderUseCase(ref.watch(ordersRepositoryProvider));
});

final rejectOrderUseCaseProvider = Provider<RejectOrderUseCase>((ref) {
  return RejectOrderUseCase(ref.watch(ordersRepositoryProvider));
});

final markOrderReadyUseCaseProvider = Provider<MarkOrderReadyUseCase>((ref) {
  return MarkOrderReadyUseCase(ref.watch(ordersRepositoryProvider));
});
