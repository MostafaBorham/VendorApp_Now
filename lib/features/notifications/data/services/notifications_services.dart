import 'dart:async';

import 'package:flutter_riverpod/legacy.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/services/device_info_service.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/exceptions/vendor_notifications_exception.dart';
import 'package:nowdelivery_vendor_app/features/notifications/data/repositories/vendor_notifications_repository_impl.dart';

class NotificationsUnreadCounterService extends StateNotifier<int> {
  NotificationsUnreadCounterService({
    required this.repository,
    this.pollingInterval = const Duration(seconds: 30),
  }) : _isDisposed = false,
       super(0);

  final VendorNotificationsRepositoryImpl repository;
  final Duration pollingInterval;

  Timer? _timer;
  bool _isDisposed;

  void reset() {
    if (!_isDisposed) state = 0;
  }

  void setStateExternal(int newValue) {
    if (!_isDisposed) state = newValue;
  }

  Future<void> refresh() async {
    try {
      final count = await repository.fetchUnreadCount();
      if (!_isDisposed) state = count;
    } on VendorNotificationsException {
      // Ignored: transient network / auth failures in polling; no user action needed.
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'NotificationsUnreadCounterService.refresh',
      );
    }
  }

  void startPolling() {
    stopPolling();
    _timer = Timer.periodic(pollingInterval, (_) => refresh());
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _isDisposed = true;
    stopPolling();
    super.dispose();
  }
}

class NotificationDeviceTokenRegistrar {
  const NotificationDeviceTokenRegistrar({
    required this.repository,
    this.deviceInfo,
  });

  final VendorNotificationsRepositoryImpl repository;
  final DeviceInfoService? deviceInfo;

  Future<void> registerTokenIfNeeded(String? token) async {
    if (token == null || token.isEmpty) {
      return;
    }
    try {
      DeviceInfo? info;
      final svc = deviceInfo;
      if (svc != null) {
        try {
          info = await svc.resolve();
        } catch (error, stack) {
          CrashReporter.recordError(
            error,
            stack,
            reason: 'NotificationDeviceTokenRegistrar.resolveDeviceInfo',
          );
        }
      }
      await repository.registerDeviceToken(
        token,
        platform: info?.platform,
        deviceName: info?.deviceName,
      );
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'NotificationDeviceTokenRegistrar.registerTokenIfNeeded',
      );
    }
  }

  Future<void> unregisterToken(String? token) async {
    if (token == null || token.isEmpty) {
      return;
    }
    try {
      await repository.unregisterDeviceToken(token);
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'NotificationDeviceTokenRegistrar.unregisterToken',
      );
    }
  }
}
