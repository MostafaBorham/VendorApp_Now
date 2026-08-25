import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/core/session/session_expiry_handler.dart';
import 'package:nowdelivery_vendor_app/core/session/vendor_session_guard.dart';

import '../../../auth/domain/repositories/vendor_session_store.dart';
import '../datasources/vendor_notifications_remote_data_source.dart';
import '../mappers/vendor_notification_mapper.dart';
import '../../domain/entities/vendor_notification.dart';
import '../../domain/exceptions/vendor_notifications_exception.dart';
import '../../domain/repositories/vendor_notifications_repository.dart';

class VendorNotificationsRepositoryImpl
    implements VendorNotificationsRepository {
  VendorNotificationsRepositoryImpl({
    VendorNotificationsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
    this._onSessionExpired,
  }) : _remote =
           remoteDataSource ??
           VendorNotificationsRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  final VendorNotificationsRemoteDataSource _remote;
  final VendorSessionStore _localStorage;
  final SessionExpiryHandler? _onSessionExpired;

  VendorSessionGuard get _sessionGuard => VendorSessionGuard(
    sessionStore: _localStorage,
    onSessionExpired: _onSessionExpired,
  );

  @override
  Future<VendorNotificationsPage> fetchNotificationsPage({
    required int page,
    int perPage = 30,
    String? category,
    bool? unreadOnly,
    String? status,
  }) async {
    try {
      final token = await _sessionGuard.requireToken(
        () => const VendorNotificationsException.unauthorized(),
      );
      final response = await _remote.fetchNotifications(
        token: token,
        page: page,
        perPage: perPage,
        category: category,
        unreadOnly: unreadOnly,
        status: status,
      );
      if (response.statusCode == 401) {
        _sessionGuard.notifySessionExpired();
        throw const VendorNotificationsException.unauthorized();
      }
      if (response.statusCode >= 500) {
        throw const VendorNotificationsException.serverFailure();
      }
      if (response.statusCode >= 400) {
        throw VendorNotificationsException.validationFailure(
          _errorMessage(response.body),
        );
      }
      final dynamic body = response.body;
      final dynamic data = body?['data'];
      final dataMap = data is Map<String, dynamic> ? data : const {};
      final rawList = dataMap['notifications'];
      final list = rawList is List ? rawList : const [];
      final notifications = <VendorNotification>[];
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          notifications.add(VendorNotificationMapper.fromMap(item));
        }
      }
      final meta = dataMap['meta'];
      final metaMap = meta is Map<String, dynamic> ? meta : const {};
      final currentPage = coerceInt(metaMap['current_page'], fallback: page);
      final lastPage = coerceInt(metaMap['last_page'], fallback: page);
      final unreadCount = coerceInt(
        dataMap['unread_count'],
        fallback: notifications.where((n) => !n.isRead).length,
      );
      return VendorNotificationsPage(
        notifications: List.unmodifiable(notifications),
        unreadCount: unreadCount,
        hasMore: currentPage < lastPage,
      );
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'VendorNotificationsRepositoryImpl.fetchNotificationsPage',
      );
      throw VendorNotificationsException.unknown(error);
    }
  }

  @override
  Future<int> fetchUnreadCount() async {
    try {
      final token = await _sessionGuard.requireToken(
        () => const VendorNotificationsException.unauthorized(),
      );
      final response = await _remote.fetchUnreadCount(token: token);
      if (response.statusCode == 401) {
        _sessionGuard.notifySessionExpired();
        throw const VendorNotificationsException.unauthorized();
      }
      if (response.statusCode >= 400) {
        throw const VendorNotificationsException.serverFailure();
      }
      final dynamic body = response.body;
      final dynamic data = body?['data'];
      final dataMap = data is Map<String, dynamic> ? data : const {};
      return coerceInt(dataMap['unread_count'], fallback: 0);
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'VendorNotificationsRepositoryImpl.fetchUnreadCount',
      );
      throw VendorNotificationsException.unknown(error);
    }
  }

  @override
  Future<void> markNotificationRead(String notificationId) async {
    try {
      final token = await _sessionGuard.requireToken(
        () => const VendorNotificationsException.unauthorized(),
      );
      final response = await _remote.markAsRead(
        token: token,
        notificationId: notificationId,
      );
      if (response.statusCode == 401) {
        _sessionGuard.notifySessionExpired();
        throw const VendorNotificationsException.unauthorized();
      }
      if (response.statusCode == 404) {
        throw const VendorNotificationsException.notificationNotFound();
      }
      if (response.statusCode >= 400) {
        throw VendorNotificationsException.validationFailure(
          _errorMessage(response.body),
        );
      }
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'VendorNotificationsRepositoryImpl.markNotificationRead',
      );
      throw VendorNotificationsException.unknown(error);
    }
  }

  @override
  Future<int> markAllNotificationsRead() async {
    try {
      final token = await _sessionGuard.requireToken(
        () => const VendorNotificationsException.unauthorized(),
      );
      final response = await _remote.markAllAsRead(token: token);
      if (response.statusCode == 401) {
        _sessionGuard.notifySessionExpired();
        throw const VendorNotificationsException.unauthorized();
      }
      if (response.statusCode >= 400) {
        throw const VendorNotificationsException.serverFailure();
      }
      final dynamic body = response.body;
      final dynamic data = body?['data'];
      final dataMap = data is Map<String, dynamic> ? data : const {};
      return coerceInt(dataMap['marked'], fallback: 0);
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'VendorNotificationsRepositoryImpl.markAllNotificationsRead',
      );
      throw VendorNotificationsException.unknown(error);
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    try {
      final token = await _sessionGuard.requireToken(
        () => const VendorNotificationsException.unauthorized(),
      );
      final response = await _remote.deleteNotification(
        token: token,
        notificationId: notificationId,
      );
      if (response.statusCode == 401) {
        _sessionGuard.notifySessionExpired();
        throw const VendorNotificationsException.unauthorized();
      }
      if (response.statusCode == 404) {
        throw const VendorNotificationsException.notificationNotFound();
      }
      if (response.statusCode >= 400) {
        throw VendorNotificationsException.validationFailure(
          _errorMessage(response.body),
        );
      }
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'VendorNotificationsRepositoryImpl.deleteNotification',
      );
      throw VendorNotificationsException.unknown(error);
    }
  }

  @override
  Future<void> registerDeviceToken(
    String token, {
    String? platform,
    String? deviceName,
  }) async {
    try {
      final authToken = await _sessionGuard.requireToken(
        () => const VendorNotificationsException.unauthorized(),
      );
      final response = await _remote.registerDeviceToken(
        token: authToken,
        deviceToken: token,
        platform: platform,
        deviceName: deviceName,
      );
      if (response.statusCode == 401) {
        _sessionGuard.notifySessionExpired();
        throw const VendorNotificationsException.unauthorized();
      }
      if (response.statusCode >= 400) {
        throw const VendorNotificationsException.serverFailure();
      }
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'VendorNotificationsRepositoryImpl.registerDeviceToken',
      );
    }
  }

  @override
  Future<void> unregisterDeviceToken(String token) async {
    try {
      final authToken = await _sessionGuard.requireToken(
        () => const VendorNotificationsException.unauthorized(),
      );
      final response = await _remote.unregisterDeviceToken(
        token: authToken,
        deviceToken: token,
      );
      if (response.statusCode == 401) {
        _sessionGuard.notifySessionExpired();
        throw const VendorNotificationsException.unauthorized();
      }
      if (response.statusCode >= 400) {
        throw const VendorNotificationsException.serverFailure();
      }
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'VendorNotificationsRepositoryImpl.unregisterDeviceToken',
      );
    }
  }

  @override
  Future<List<NotificationPreference>> fetchNotificationPreferences() async {
    try {
      final token = await _sessionGuard.requireToken(
        () => const VendorNotificationsException.unauthorized(),
      );
      final response = await _remote.fetchPreferences(token: token);
      if (response.statusCode == 401) {
        _sessionGuard.notifySessionExpired();
        throw const VendorNotificationsException.unauthorized();
      }
      if (response.statusCode >= 400) {
        throw const VendorNotificationsException.serverFailure();
      }
      final dynamic body = response.body;
      final dynamic data = body?['data'];
      final dataMap = data is Map<String, dynamic> ? data : const {};
      final raw = dataMap['preferences'];
      final list = raw is List ? raw : const [];
      final result = <NotificationPreference>[];
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          result.add(VendorNotificationMapper.preferenceFromMap(item));
        }
      }
      return List.unmodifiable(result);
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason:
            'VendorNotificationsRepositoryImpl.fetchNotificationPreferences',
      );
      throw VendorNotificationsException.unknown(error);
    }
  }

  @override
  Future<List<NotificationPreference>> updateNotificationPreferences(
    List<NotificationPreferenceUpdate> updates,
  ) async {
    try {
      final token = await _sessionGuard.requireToken(
        () => const VendorNotificationsException.unauthorized(),
      );
      final response = await _remote.updatePreferences(
        token: token,
        updates: updates,
      );
      if (response.statusCode == 401) {
        _sessionGuard.notifySessionExpired();
        throw const VendorNotificationsException.unauthorized();
      }
      if (response.statusCode >= 400) {
        throw const VendorNotificationsException.serverFailure();
      }
      final dynamic body = response.body;
      final dynamic data = body?['data'];
      final dataMap = data is Map<String, dynamic> ? data : const {};
      final raw = dataMap['preferences'];
      final list = raw is List ? raw : const [];
      final result = <NotificationPreference>[];
      for (final item in list) {
        if (item is Map<String, dynamic>) {
          result.add(VendorNotificationMapper.preferenceFromMap(item));
        }
      }
      return List.unmodifiable(result);
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason:
            'VendorNotificationsRepositoryImpl.updateNotificationPreferences',
      );
      throw VendorNotificationsException.unknown(error);
    }
  }

  String _errorMessage(dynamic body) {
    if (body is Map<String, dynamic>) {
      final msg = body['message'];
      if (msg is String && msg.isNotEmpty) {
        return msg;
      }
    }
    return '';
  }

  void dispose() {}
}
