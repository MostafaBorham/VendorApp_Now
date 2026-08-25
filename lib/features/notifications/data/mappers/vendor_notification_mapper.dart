import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/entities/vendor_notification.dart';

class VendorNotificationMapper {
  static VendorNotification fromMap(Map<String, dynamic> map) {
    final data = map['data'];
    final dataMap = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};

    final createdRaw = map['created_at'];
    final created = createdRaw is String
        ? DateTime.tryParse(createdRaw) ?? DateTime.now()
        : DateTime.now();

    final readRaw = map['read_at'];
    final readAt = readRaw is String ? DateTime.tryParse(readRaw) : null;
    final type = map['type'] is String ? map['type'] as String : '';

    return VendorNotification(
      id: map['id'] is String ? map['id'] as String : '',
      type: type,
      category: map['category'] is String ? map['category'] as String : '',
      title: dataMap['title'] is String
          ? dataMap['title'] as String
          : (map['title'] is String ? map['title'] as String : ''),
      body: dataMap['body'] is String
          ? dataMap['body'] as String
          : (map['body'] is String ? map['body'] as String : ''),
      isRead: map['is_read'] == true || readAt != null,
      createdAt: created,
      readAt: readAt,
      iconKey: map['icon'] is String ? map['icon'] as String : null,
      payload: _toPayload(type, dataMap),
    );
  }

  static NotificationActionPayload _toPayload(
    String type,
    Map<String, dynamic> data,
  ) {
    if (type.startsWith('order.') || type.startsWith('delivery.')) {
      return OrderNotificationPayload(
        orderId: data['order_id'] ?? data['id'],
        orderNumber: data['order_number'] is String
            ? data['order_number'] as String
            : null,
        location: data['location'] is String
            ? data['location'] as String
            : null,
        total: _toDouble(data['total']),
        raw: data,
      );
    }
    if (type.startsWith('support_ticket.') ||
        type.startsWith('support_chat.')) {
      final ticketIdRaw = data['ticket_id'] ?? data['id'];
      final int? ticketId;
      if (ticketIdRaw is int) {
        ticketId = ticketIdRaw;
      } else if (ticketIdRaw is String) {
        ticketId = int.tryParse(ticketIdRaw);
      } else {
        ticketId = null;
      }
      return TicketNotificationPayload(
        ticketId: ticketId,
        ticketNumber: data['ticket_number'] is String
            ? data['ticket_number'] as String
            : (ticketId != null ? '#$ticketId' : null),
        preview: data['preview'] is String ? data['preview'] as String : null,
        raw: data,
      );
    }
    if (type.startsWith('account.')) {
      return AccountNotificationPayload(raw: data);
    }
    if (type.startsWith('wallet.')) {
      return WalletNotificationPayload(
        amount: _toDouble(data['amount']),
        currency: data['currency'] is String
            ? data['currency'] as String
            : null,
        transactionId: data['transaction_id'] ?? data['id'],
        raw: data,
      );
    }
    if (type.startsWith('catalog.')) {
      return CatalogNotificationPayload(
        productId: data['product_id'] ?? data['id'],
        sku: data['sku'] is String ? data['sku'] as String : null,
        productName: data['product_name'] is String
            ? data['product_name'] as String
            : null,
        raw: data,
      );
    }
    if (type.startsWith('violation.')) {
      return ViolationNotificationPayload(
        violationId: data['violation_id'] ?? data['id'],
        code: data['code'] is String ? data['code'] as String : null,
        description: data['description'] is String
            ? data['description'] as String
            : null,
        raw: data,
      );
    }
    if (type.startsWith('system.')) {
      return SystemNotificationPayload(
        announcementId: data['announcement_id'] ?? data['id'],
        title: data['title'] is String ? data['title'] as String : null,
        raw: data,
      );
    }
    return UnknownNotificationPayload(data);
  }

  static double? _toDouble(Object? v) {
    if (v == null) return null;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static final Map<String, NotificationIconMapping> _iconCache = {
    'truck': NotificationIconMapping(
      asset: AppSvgIcons.notificationDeliveryIcon,
      background: AppColors.secondary100,
    ),
    'box': NotificationIconMapping(
      asset: AppSvgIcons.notificationDeliveryIcon,
      background: AppColors.secondary100,
    ),
    'check': NotificationIconMapping(
      asset: AppSvgIcons.notificationGiftIcon,
      background: AppColors.purpleAlpha10,
    ),
    'wallet': NotificationIconMapping(
      asset: AppSvgIcons.notificationGiftIcon,
      background: AppColors.purpleAlpha10,
    ),
    'x': NotificationIconMapping(
      asset: AppSvgIcons.notificationDiscountIcon,
      background: Color(0x1AE7433D),
    ),
    'bell': NotificationIconMapping(
      asset: AppSvgIcons.notificationDiscountIcon,
      background: AppColors.secondary100,
    ),
    'chat': NotificationIconMapping(
      asset: AppSvgIcons.notificationMessagesIcon,
      background: AppColors.greenAlpha10,
    ),
    'alert': NotificationIconMapping(
      asset: AppSvgIcons.notificationDiscountIcon,
      background: Color(0x26F79E07),
    ),
    'account': NotificationIconMapping(
      asset: AppSvgIcons.notificationMessagesIcon,
      background: AppColors.blueAlpha15,
    ),
  };

  static const NotificationIconMapping _fallbackIcon = NotificationIconMapping(
    asset: null,
    background: null,
  );

  static NotificationIconMapping resolveIcon(String? iconKey, String type) {
    final key = iconKey ?? _iconKeyFromType(type);
    return _iconCache[key] ?? _fallbackIcon;
  }

  static String _iconKeyFromType(String type) {
    if (type.startsWith('order.') || type.startsWith('delivery.')) {
      return 'truck';
    }
    if (type.startsWith('wallet.')) {
      return 'wallet';
    }
    if (type.startsWith('account.')) {
      return 'account';
    }
    if (type.startsWith('catalog.')) {
      return 'box';
    }
    if (type.startsWith('violation.')) {
      return 'alert';
    }
    if (type.startsWith('support_chat.') ||
        type.startsWith('support_ticket.')) {
      return 'chat';
    }
    if (type.startsWith('system.')) {
      return 'bell';
    }
    return 'bell';
  }

  static String resolveActionLabel(
    VendorNotification notification, {
    required String trackOrderLabel,
    required String shopNowLabel,
    required String receivePointsLabel,
    required String chatNowLabel,
    required String viewDetailsLabel,
  }) {
    final type = notification.type;
    if (type.startsWith('order.')) return trackOrderLabel;
    if (type.startsWith('delivery.')) return trackOrderLabel;
    if (type == 'wallet.credited') return receivePointsLabel;
    if (type.startsWith('wallet.')) return viewDetailsLabel;
    if (type.startsWith('support_chat.') ||
        type.startsWith('support_ticket.')) {
      return chatNowLabel;
    }
    if (type.startsWith('catalog.')) return viewDetailsLabel;
    if (type.startsWith('violation.')) return viewDetailsLabel;
    if (type.startsWith('system.')) return shopNowLabel;
    if (type.startsWith('account.')) return viewDetailsLabel;
    final dataLabel = notification.data['action_label'];
    if (dataLabel is String && dataLabel.isNotEmpty) return dataLabel;
    return viewDetailsLabel;
  }

  static NotificationPreference preferenceFromMap(Map<String, dynamic> map) {
    final type = map['type'] is String ? map['type'] as String : '';
    final category = map['category'] is String ? map['category'] as String : '';
    final label = map['label'] is String ? map['label'] as String : '';
    final rawChannels = map['channels'];
    final channels = <NotificationPreferenceChannel>[];
    if (rawChannels is List) {
      for (final ch in rawChannels) {
        if (ch is Map<String, dynamic>) {
          final c = ch['channel'] is String ? ch['channel'] as String : '';
          final enabled = ch['enabled'] == true;
          channels.add(
            NotificationPreferenceChannel(channel: c, enabled: enabled),
          );
        }
      }
    }
    return NotificationPreference(
      type: type,
      category: category,
      label: label,
      channels: List.unmodifiable(channels),
    );
  }
}
