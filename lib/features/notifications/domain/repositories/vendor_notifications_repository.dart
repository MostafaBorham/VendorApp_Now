import '../entities/vendor_notification.dart';

abstract class VendorNotificationsRepository {
  Future<VendorNotificationsPage> fetchNotificationsPage({
    required int page,
    int perPage = 30,
    String? category,
    bool? unreadOnly,
    String? status,
  });

  Future<int> fetchUnreadCount();

  Future<void> markNotificationRead(String notificationId);

  Future<int> markAllNotificationsRead();

  Future<void> deleteNotification(String notificationId);

  Future<void> registerDeviceToken(
    String token, {
    String? platform,
    String? deviceName,
  });

  Future<void> unregisterDeviceToken(String token);

  Future<List<NotificationPreference>> fetchNotificationPreferences();

  Future<List<NotificationPreference>> updateNotificationPreferences(
    List<NotificationPreferenceUpdate> updates,
  );
}
