import '../entities/vendor_notification.dart';

class FetchNotificationsPageQuery {
  const FetchNotificationsPageQuery({
    required this.page,
    this.perPage = 30,
    this.category,
    this.unreadOnly,
    this.status,
  });

  final int page;
  final int perPage;
  final String? category;
  final bool? unreadOnly;
  final String? status;
}

class MarkNotificationReadCommand {
  const MarkNotificationReadCommand(this.notificationId);

  final String notificationId;
}

class MarkAllNotificationsReadCommand {
  const MarkAllNotificationsReadCommand();
}

class DeleteNotificationCommand {
  const DeleteNotificationCommand(this.notificationId);

  final String notificationId;
}

class RegisterDeviceTokenCommand {
  const RegisterDeviceTokenCommand(
    this.token, {
    this.platform,
    this.deviceName,
  });

  final String token;
  final String? platform;
  final String? deviceName;
}

class UnregisterDeviceTokenCommand {
  const UnregisterDeviceTokenCommand(this.token);

  final String token;
}

class FetchNotificationPreferencesQuery {
  const FetchNotificationPreferencesQuery();
}

class UpdateNotificationPreferencesCommand {
  const UpdateNotificationPreferencesCommand({required this.toggles});

  final List<NotificationPreferenceUpdate> toggles;
}
