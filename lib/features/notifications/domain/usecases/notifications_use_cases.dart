import '../entities/vendor_notification.dart';
import '../repositories/vendor_notifications_repository.dart';
import 'notifications_queries.dart';

class FetchNotificationsPageUseCase {
  const FetchNotificationsPageUseCase(this._repository);

  final VendorNotificationsRepository _repository;

  Future<VendorNotificationsPage> call(FetchNotificationsPageQuery query) {
    return _repository.fetchNotificationsPage(
      page: query.page,
      perPage: query.perPage,
      category: query.category,
      unreadOnly: query.unreadOnly,
      status: query.status,
    );
  }
}

class FetchUnreadCountUseCase {
  const FetchUnreadCountUseCase(this._repository);

  final VendorNotificationsRepository _repository;

  Future<int> call() => _repository.fetchUnreadCount();
}

class MarkNotificationReadUseCase {
  const MarkNotificationReadUseCase(this._repository);

  final VendorNotificationsRepository _repository;

  Future<void> call(MarkNotificationReadCommand command) {
    return _repository.markNotificationRead(command.notificationId);
  }
}

class MarkAllNotificationsReadUseCase {
  const MarkAllNotificationsReadUseCase(this._repository);

  final VendorNotificationsRepository _repository;

  Future<int> call(MarkAllNotificationsReadCommand command) {
    return _repository.markAllNotificationsRead();
  }
}

class DeleteNotificationUseCase {
  const DeleteNotificationUseCase(this._repository);

  final VendorNotificationsRepository _repository;

  Future<void> call(DeleteNotificationCommand command) {
    return _repository.deleteNotification(command.notificationId);
  }
}

class RegisterDeviceTokenUseCase {
  const RegisterDeviceTokenUseCase(this._repository);

  final VendorNotificationsRepository _repository;

  Future<void> call(RegisterDeviceTokenCommand command) {
    return _repository.registerDeviceToken(
      command.token,
      platform: command.platform,
      deviceName: command.deviceName,
    );
  }
}

class UnregisterDeviceTokenUseCase {
  const UnregisterDeviceTokenUseCase(this._repository);

  final VendorNotificationsRepository _repository;

  Future<void> call(UnregisterDeviceTokenCommand command) {
    return _repository.unregisterDeviceToken(command.token);
  }
}

class FetchNotificationPreferencesUseCase {
  const FetchNotificationPreferencesUseCase(this._repository);

  final VendorNotificationsRepository _repository;

  Future<List<NotificationPreference>> call(
    FetchNotificationPreferencesQuery query,
  ) {
    return _repository.fetchNotificationPreferences();
  }
}

class UpdateNotificationPreferencesUseCase {
  const UpdateNotificationPreferencesUseCase(this._repository);

  final VendorNotificationsRepository _repository;

  Future<List<NotificationPreference>> call(
    UpdateNotificationPreferencesCommand command,
  ) {
    return _repository.updateNotificationPreferences(command.toggles);
  }
}
