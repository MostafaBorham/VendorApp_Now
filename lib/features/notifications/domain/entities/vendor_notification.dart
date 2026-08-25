import 'package:flutter/material.dart';

sealed class NotificationActionPayload {
  const NotificationActionPayload();

  Map<String, dynamic> get raw => const {};

  R when<R>({
    required R Function(OrderNotificationPayload) order,
    required R Function(TicketNotificationPayload) ticket,
    required R Function(AccountNotificationPayload) account,
    required R Function(WalletNotificationPayload) wallet,
    required R Function(CatalogNotificationPayload) catalog,
    required R Function(ViolationNotificationPayload) violation,
    required R Function(SystemNotificationPayload) system,
    required R Function(UnknownNotificationPayload) unknown,
  }) {
    final self = this;
    return switch (self) {
      OrderNotificationPayload() => order(self),
      TicketNotificationPayload() => ticket(self),
      AccountNotificationPayload() => account(self),
      WalletNotificationPayload() => wallet(self),
      CatalogNotificationPayload() => catalog(self),
      ViolationNotificationPayload() => violation(self),
      SystemNotificationPayload() => system(self),
      UnknownNotificationPayload() => unknown(self),
    };
  }
}

class OrderNotificationPayload extends NotificationActionPayload {
  const OrderNotificationPayload({
    this.orderId,
    this.orderNumber,
    this.location,
    this.total,
    this.raw = const {},
  });

  final Object? orderId;
  final String? orderNumber;
  final String? location;
  final double? total;
  @override
  final Map<String, dynamic> raw;
}

class TicketNotificationPayload extends NotificationActionPayload {
  const TicketNotificationPayload({
    this.ticketId,
    this.ticketNumber,
    this.preview,
    this.raw = const {},
  });

  final int? ticketId;
  final String? ticketNumber;
  final String? preview;
  @override
  final Map<String, dynamic> raw;
}

class AccountNotificationPayload extends NotificationActionPayload {
  const AccountNotificationPayload({this.raw = const {}});

  @override
  final Map<String, dynamic> raw;
}

class WalletNotificationPayload extends NotificationActionPayload {
  const WalletNotificationPayload({
    this.amount,
    this.currency,
    this.transactionId,
    this.raw = const {},
  });

  final double? amount;
  final String? currency;
  final Object? transactionId;
  @override
  final Map<String, dynamic> raw;
}

class CatalogNotificationPayload extends NotificationActionPayload {
  const CatalogNotificationPayload({
    this.productId,
    this.sku,
    this.productName,
    this.raw = const {},
  });

  final Object? productId;
  final String? sku;
  final String? productName;
  @override
  final Map<String, dynamic> raw;
}

class ViolationNotificationPayload extends NotificationActionPayload {
  const ViolationNotificationPayload({
    this.violationId,
    this.code,
    this.description,
    this.raw = const {},
  });

  final Object? violationId;
  final String? code;
  final String? description;
  @override
  final Map<String, dynamic> raw;
}

class SystemNotificationPayload extends NotificationActionPayload {
  const SystemNotificationPayload({
    this.announcementId,
    this.title,
    this.raw = const {},
  });

  final Object? announcementId;
  final String? title;
  @override
  final Map<String, dynamic> raw;
}

class UnknownNotificationPayload extends NotificationActionPayload {
  const UnknownNotificationPayload(this.raw);

  @override
  final Map<String, dynamic> raw;
}

class VendorNotification {
  const VendorNotification({
    required this.id,
    required this.type,
    required this.category,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
    this.iconKey,
    this.payload = const UnknownNotificationPayload({}),
    this.readAt,
  });

  final String id;
  final String type;
  final String category;
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  final String? iconKey;
  final NotificationActionPayload payload;

  Map<String, dynamic> get data => payload.raw;

  VendorNotification copyWith({
    String? id,
    String? type,
    String? category,
    String? title,
    String? body,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
    String? iconKey,
    NotificationActionPayload? payload,
    bool clearReadAt = false,
  }) {
    return VendorNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      category: category ?? this.category,
      title: title ?? this.title,
      body: body ?? this.body,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: clearReadAt ? null : (readAt ?? this.readAt),
      iconKey: iconKey ?? this.iconKey,
      payload: payload ?? this.payload,
    );
  }
}

class VendorNotificationsPage {
  const VendorNotificationsPage({
    required this.notifications,
    required this.unreadCount,
    required this.hasMore,
  });

  final List<VendorNotification> notifications;
  final int unreadCount;
  final bool hasMore;
}

class NotificationIconMapping {
  const NotificationIconMapping({
    required this.asset,
    required this.background,
  });

  final String? asset;
  final Color? background;
}

class NotificationPreference {
  const NotificationPreference({
    required this.type,
    required this.category,
    required this.label,
    required this.channels,
  });

  final String type;
  final String category;
  final String label;
  final List<NotificationPreferenceChannel> channels;

  NotificationPreference copyWithChannelsUpdated(
    String channelKey,
    bool enabled,
  ) {
    return NotificationPreference(
      type: type,
      category: category,
      label: label,
      channels: channels
          .map(
            (c) => c.channel == channelKey ? c.copyWith(enabled: enabled) : c,
          )
          .toList(growable: false),
    );
  }
}

class NotificationPreferenceChannel {
  const NotificationPreferenceChannel({
    required this.channel,
    required this.enabled,
  });

  final String channel;
  final bool enabled;

  NotificationPreferenceChannel copyWith({bool? enabled}) {
    return NotificationPreferenceChannel(
      channel: channel,
      enabled: enabled ?? this.enabled,
    );
  }
}

class NotificationPreferenceUpdate {
  const NotificationPreferenceUpdate({
    required this.type,
    required this.category,
    required this.channel,
    required this.enabled,
  });

  final String type;
  final String category;
  final String channel;
  final bool enabled;
}
