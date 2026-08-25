import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:nowdelivery_vendor_app/core/di/network_providers.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';
import 'package:nowdelivery_vendor_app/core/services/device_info_service.dart';

import '../data/repositories/vendor_notifications_repository_impl.dart';
import '../data/services/firebase_notification_service.dart';
import '../data/services/notifications_services.dart';
import '../domain/usecases/notifications_use_cases.dart';

final deviceInfoServiceProvider = Provider<DeviceInfoService>((ref) {
  return DeviceInfoService();
});

final firebaseNotificationServiceProvider =
    Provider<FirebaseNotificationService>((ref) {
      return FirebaseNotificationService.instance;
    });

final notificationsRepositoryProvider =
    Provider<VendorNotificationsRepositoryImpl>((ref) {
      final repository = VendorNotificationsRepositoryImpl(
        client: ref.watch(httpClientProvider),
        localStorage: ref.watch(sessionStoreProvider),
        onSessionExpired: ref
            .watch(appSessionCoordinatorProvider)
            .handleSessionExpired,
      );
      ref.onDispose(repository.dispose);
      return repository;
    });

final notificationsUnreadCounterServiceProvider =
    StateNotifierProvider<NotificationsUnreadCounterService, int>((ref) {
      final service = NotificationsUnreadCounterService(
        repository: ref.watch(notificationsRepositoryProvider),
      );
      ref.onDispose(service.dispose);
      return service;
    });

final fetchNotificationsPageUseCaseProvider =
    Provider<FetchNotificationsPageUseCase>((ref) {
      return FetchNotificationsPageUseCase(
        ref.watch(notificationsRepositoryProvider),
      );
    });

final markNotificationReadUseCaseProvider =
    Provider<MarkNotificationReadUseCase>((ref) {
      return MarkNotificationReadUseCase(
        ref.watch(notificationsRepositoryProvider),
      );
    });

final markAllNotificationsReadUseCaseProvider =
    Provider<MarkAllNotificationsReadUseCase>((ref) {
      return MarkAllNotificationsReadUseCase(
        ref.watch(notificationsRepositoryProvider),
      );
    });

final deleteNotificationUseCaseProvider = Provider<DeleteNotificationUseCase>((
  ref,
) {
  return DeleteNotificationUseCase(ref.watch(notificationsRepositoryProvider));
});

final notificationDeviceTokenRegistrarProvider =
    Provider<NotificationDeviceTokenRegistrar>((ref) {
      return NotificationDeviceTokenRegistrar(
        repository: ref.watch(notificationsRepositoryProvider),
        deviceInfo: ref.watch(deviceInfoServiceProvider),
      );
    });

final fetchNotificationPreferencesUseCaseProvider =
    Provider<FetchNotificationPreferencesUseCase>((ref) {
      return FetchNotificationPreferencesUseCase(
        ref.watch(notificationsRepositoryProvider),
      );
    });

final updateNotificationPreferencesUseCaseProvider =
    Provider<UpdateNotificationPreferencesUseCase>((ref) {
      return UpdateNotificationPreferencesUseCase(
        ref.watch(notificationsRepositoryProvider),
      );
    });
