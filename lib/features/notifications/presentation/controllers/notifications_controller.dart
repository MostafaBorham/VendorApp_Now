import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/paginated_list_controller.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/entities/vendor_notification.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/exceptions/vendor_notifications_exception.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/usecases/notifications_queries.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/usecases/notifications_use_cases.dart';

class NotificationsOperationMessages {
  const NotificationsOperationMessages({
    required this.loadMoreFailed,
    required this.markReadFailed,
    required this.deleteFailed,
  });

  final String loadMoreFailed;
  final String markReadFailed;
  final String deleteFailed;
}

class NotificationsController
    extends PaginatedListController<VendorNotification> {
  NotificationsController({
    required this.fetchNotificationsPage,
    required this.markNotificationRead,
    required this.deleteNotification,
    required this.messages,
    required this.onMessage,
    this.onUnreadCountBroadcast,
  });

  final FetchNotificationsPageUseCase fetchNotificationsPage;
  final MarkNotificationReadUseCase markNotificationRead;
  final DeleteNotificationUseCase deleteNotification;
  final ValueChanged<String> onMessage;
  final ValueChanged<int>? onUnreadCountBroadcast;
  NotificationsOperationMessages messages;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  Future<void> loadNotifications() async {
    await loadFirstPage();
  }

  void _broadcastUnread() {
    final cb = onUnreadCountBroadcast;
    if (cb != null) cb(_unreadCount);
  }

  @override
  Future<AppResult<PaginatedItemsPage<VendorNotification>>> fetchPage(
    int page,
  ) async {
    try {
      final value = await fetchNotificationsPage(
        FetchNotificationsPageQuery(page: page, perPage: 30),
      );
      _unreadCount = value.unreadCount;
      _broadcastUnread();
      return AppSuccess(
        PaginatedItemsPage<VendorNotification>(
          items: value.notifications,
          hasMore: value.hasMore,
        ),
      );
    } catch (error) {
      return AppFailureResult(_mapError(error));
    }
  }

  @override
  bool isNetworkFailure(Object error) {
    return (error is VendorNotificationsException && error.isNetworkFailure) ||
        super.isNetworkFailure(error);
  }

  @override
  void onLoadMoreFailed() {
    onMessage(messages.loadMoreFailed);
  }

  Future<void> markRead(String notificationId) async {
    if (notificationId.isEmpty) return;
    final currentItems = state.items;
    final index = currentItems.indexWhere((n) => n.id == notificationId);
    if (index == -1) return;
    final existing = currentItems[index];
    if (existing.isRead) return;

    final previousUnread = _unreadCount;
    final previousItems = List<VendorNotification>.from(currentItems);
    mutateItems((items) {
      final copy = List<VendorNotification>.from(items);
      final i = copy.indexWhere((n) => n.id == notificationId);
      if (i != -1) {
        copy[i] = copy[i].copyWith(isRead: true, readAt: DateTime.now());
      }
      return copy;
    });
    if (_unreadCount > 0) {
      _unreadCount = _unreadCount - 1;
    }
    refresh();

    try {
      await markNotificationRead(MarkNotificationReadCommand(notificationId));
      _broadcastUnread();
    } catch (error) {
      if (error is VendorNotificationsException &&
          error.kind == VendorNotificationsFailureKind.unknown &&
          (error.message ?? '').contains('Notification not found')) {
        _broadcastUnread();
        return;
      }
      mutateItems((_) => List.unmodifiable(previousItems));
      _unreadCount = previousUnread;
      refresh();
      _broadcastUnread();
      onMessage(messages.markReadFailed);
    }
  }

  Future<void> delete(String notificationId) async {
    if (notificationId.isEmpty) return;
    final currentItems = state.items;
    final index = currentItems.indexWhere((n) => n.id == notificationId);
    if (index == -1) return;
    final existing = currentItems[index];
    final wasUnread = !existing.isRead;
    final previousUnread = _unreadCount;
    final previousItems = List<VendorNotification>.from(currentItems);

    mutateItems((items) {
      return items.where((n) => n.id != notificationId).toList(growable: false);
    });
    if (wasUnread && _unreadCount > 0) {
      _unreadCount = _unreadCount - 1;
    }
    refresh();

    try {
      await deleteNotification(DeleteNotificationCommand(notificationId));
      _broadcastUnread();
    } catch (error) {
      if (error is VendorNotificationsException &&
          (error.message ?? '').contains('Notification not found')) {
        _broadcastUnread();
        return;
      }
      mutateItems((_) => List.unmodifiable(previousItems));
      _unreadCount = previousUnread;
      refresh();
      _broadcastUnread();
      onMessage(messages.deleteFailed);
    }
  }

  AppFailure _mapError(Object error) {
    if (error is AppFailure) return error;
    if (error is VendorNotificationsException) {
      switch (error.kind) {
        case VendorNotificationsFailureKind.network:
          return NetworkFailure(message: error.message ?? '');
        case VendorNotificationsFailureKind.unauthenticated:
          return UnauthorizedFailure(
            message: error.message ?? '',
            statusCode: error.statusCode,
          );
        case VendorNotificationsFailureKind.validation:
          return ValidationFailure(
            code: 'notifications_validation',
            message: error.message ?? '',
            statusCode: error.statusCode,
          );
        case VendorNotificationsFailureKind.server:
          return ServerFailure(
            code: 'notifications_server',
            message: error.message ?? '',
            statusCode: error.statusCode,
          );
        case VendorNotificationsFailureKind.unknown:
          return UnknownFailure(
            message: error.message ?? error.toString(),
            statusCode: error.statusCode,
          );
      }
    }
    return UnknownFailure(message: error.toString());
  }
}
