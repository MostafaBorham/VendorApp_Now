import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../../data/mappers/vendor_notification_mapper.dart';
import '../../domain/entities/vendor_notification.dart';

/// One notification exactly as the design renders it. The fields mirror the
/// card's slots, not an API payload.
class NotificationItem {
  const NotificationItem({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.timeLabel,
    this.iconAsset,
    this.iconBackground,
    this.isUnread = true,
    this.notificationId,
  });

  final String? notificationId;
  final String title;
  final String body;
  final String actionLabel;
  final String timeLabel;
  final String? iconAsset;
  final Color? iconBackground;
  final bool isUnread;

  static NotificationItem fromVendorNotification(
    BuildContext context,
    VendorNotification notification,
  ) {
    final icon = VendorNotificationMapper.resolveIcon(
      notification.iconKey,
      notification.type,
    );
    final locale = Localizations.localeOf(context).toString();
    final timeLabel = _formatTimeLabel(context, notification.createdAt, locale);
    final actionLabel = VendorNotificationMapper.resolveActionLabel(
      notification,
      trackOrderLabel: _trackOrderLabel(context),
      shopNowLabel: _shopNowLabel(context),
      receivePointsLabel: _receivePointsLabel(context),
      chatNowLabel: _chatNowLabel(context),
      viewDetailsLabel: _viewDetailsLabel(context),
    );

    return NotificationItem(
      notificationId: notification.id,
      title: notification.title.isNotEmpty
          ? notification.title
          : _fallbackTitle(notification.type, context),
      body: notification.body.isNotEmpty
          ? notification.body
          : _fallbackBody(notification.type, context),
      actionLabel: actionLabel,
      timeLabel: timeLabel,
      iconAsset: icon.asset,
      iconBackground: icon.background,
      isUnread: !notification.isRead,
    );
  }

  static String _formatTimeLabel(
    BuildContext context,
    DateTime date,
    String locale,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final notificationDay = DateTime(date.year, date.month, date.day);

    if (notificationDay == today) {
      final difference = now.difference(date);
      if (difference.inMinutes < 1) {
        return context.translate.notificationsTimeNow;
      }
      if (difference.inMinutes < 60) {
        return context.translate.notificationsTimeMinutesAgo(
          '${difference.inMinutes}',
        );
      }
      if (difference.inHours < 24) {
        return context.translate.notificationsTimeHoursAgo(
          '${difference.inHours}',
        );
      }
      return context.translate.notificationsTimeNow;
    }
    if (notificationDay == yesterday) {
      return '${context.translate.notificationsTimeYesterdayShort} ${DateFormat('HH:mm', locale).format(date)}';
    }
    return DateFormat('yyyy/M/d', locale).format(date);
  }

  static String _fallbackTitle(String type, BuildContext context) {
    switch (type) {
      case 'order.placed':
        return context.translate.notificationsFbTitleOrderPlaced;
      case 'order.confirmed':
        return context.translate.notificationsFbTitleOrderConfirmed;
      case 'order.cancelled':
        return context.translate.notificationsFbTitleOrderCancelled;
      case 'order.rejected':
        return context.translate.notificationsFbTitleOrderRejected;
      case 'order.on_the_way':
        return context.translate.notificationsFbTitleOrderOnTheWay;
      case 'order.delivered':
        return context.translate.notificationsFbTitleOrderDelivered;
      case 'delivery.offered':
        return context.translate.notificationsFbTitleDeliveryOffered;
      case 'delivery.assigned':
        return context.translate.notificationsFbTitleDeliveryAssigned;
      case 'delivery.picked_up':
        return context.translate.notificationsFbTitleDeliveryPickedUp;
      case 'delivery.completed':
        return context.translate.notificationsFbTitleDeliveryCompleted;
      case 'wallet.credited':
        return context.translate.notificationsFbTitleWalletCredited;
      case 'wallet.debited':
        return context.translate.notificationsFbTitleWalletDebited;
      case 'wallet.payout_processed':
        return context.translate.notificationsFbTitleWalletPayoutProcessed;
      case 'account.approved':
        return context.translate.notificationsFbTitleAccountApproved;
      case 'account.rejected':
        return context.translate.notificationsFbTitleAccountRejected;
      case 'account.suspended':
        return context.translate.notificationsFbTitleAccountSuspended;
      case 'catalog.review_approved':
        return context.translate.notificationsFbTitleCatalogReviewApproved;
      case 'catalog.review_rejected':
        return context.translate.notificationsFbTitleCatalogReviewRejected;
      case 'violation.issued':
        return context.translate.notificationsFbTitleViolationIssued;
      case 'violation.status_changed':
        return context.translate.notificationsFbTitleViolationStatusChanged;
      case 'system.announcement':
        return context.translate.notificationsFbTitleSystemAnnouncement;
      case 'support_chat.message_received':
        return context.translate.notificationsFbTitleSupportChatMsgReceived;
      case 'support_ticket.created':
        return context.translate.notificationsFbTitleSupportTicketCreated;
      case 'support_ticket.status_changed':
        return context.translate.notificationsFbTitleSupportTicketStatusChanged;
      case 'support_ticket.reply_received':
        return context.translate.notificationsFbTitleSupportTicketReplyReceived;
      default:
        return context.translate.notificationsFbTitleDefault;
    }
  }

  static String _fallbackBody(String type, BuildContext context) {
    switch (type) {
      case 'order.placed':
        return context.translate.notificationsFbBodyOrderPlaced;
      case 'order.confirmed':
        return context.translate.notificationsFbBodyOrderConfirmed;
      case 'order.cancelled':
        return context.translate.notificationsFbBodyOrderCancelled;
      case 'order.rejected':
        return context.translate.notificationsFbBodyOrderRejected;
      case 'order.on_the_way':
        return context.translate.notificationsFbBodyOrderOnTheWay;
      case 'order.delivered':
        return context.translate.notificationsFbBodyOrderDelivered;
      case 'delivery.offered':
        return context.translate.notificationsFbBodyDeliveryOffered;
      case 'delivery.assigned':
        return context.translate.notificationsFbBodyDeliveryAssigned;
      case 'delivery.picked_up':
        return context.translate.notificationsFbBodyDeliveryPickedUp;
      case 'delivery.completed':
        return context.translate.notificationsFbBodyDeliveryCompleted;
      case 'wallet.credited':
        return context.translate.notificationsFbBodyWalletCredited;
      case 'wallet.debited':
        return context.translate.notificationsFbBodyWalletDebited;
      case 'wallet.payout_processed':
        return context.translate.notificationsFbBodyWalletPayoutProcessed;
      case 'account.approved':
        return context.translate.notificationsFbBodyAccountApproved;
      case 'account.rejected':
        return context.translate.notificationsFbBodyAccountRejected;
      case 'account.suspended':
        return context.translate.notificationsFbBodyAccountSuspended;
      case 'catalog.review_approved':
        return context.translate.notificationsFbBodyCatalogReviewApproved;
      case 'catalog.review_rejected':
        return context.translate.notificationsFbBodyCatalogReviewRejected;
      case 'violation.issued':
        return context.translate.notificationsFbBodyViolationIssued;
      case 'violation.status_changed':
        return context.translate.notificationsFbBodyViolationStatusChanged;
      case 'system.announcement':
        return context.translate.notificationsFbBodySystemAnnouncement;
      case 'support_ticket.created':
        return context.translate.notificationsFbBodySupportTicketCreated;
      case 'support_ticket.status_changed':
        return context.translate.notificationsFbBodySupportTicketStatusChanged;
      case 'support_ticket.reply_received':
        return context.translate.notificationsFbBodySupportTicketReplyReceived;
      case 'support_chat.message_received':
        return context.translate.notificationsFbBodySupportChatMsgReceived;
      default:
        return context.translate.notificationsFbBodyDefault;
    }
  }

  static String _trackOrderLabel(BuildContext context) =>
      context.translate.notificationsActionTrackOrder;
  static String _shopNowLabel(BuildContext context) =>
      context.translate.notificationsActionShopNow;
  static String _receivePointsLabel(BuildContext context) =>
      context.translate.notificationsActionReceivePoints;
  static String _chatNowLabel(BuildContext context) =>
      context.translate.notificationsActionChatNow;
  static String _viewDetailsLabel(BuildContext context) =>
      context.translate.notificationsActionViewDetails;
}

/// A notification row: unread dot and title, the message, then the action link
/// and timestamp, with a tinted glyph tile on the end edge. Accepts a long press
/// for secondary actions (e.g. delete) without changing the visual layout.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    super.key,
    required this.item,
    this.onTap,
    this.onLongPress,
  });

  final NotificationItem item;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.neutral200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CommonText(
                          item.title,
                          fontSize: 16,
                          weight: FontWeight.w600,
                          color: AppColors.neutral1000,
                          maxlines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(8),
                      Opacity(
                        opacity: item.isUnread ? 1 : 0,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  CommonText(
                    item.body,
                    fontSize: 14,
                    weight: FontWeight.w400,
                    color: AppColors.neutral700,
                  ),
                  const Gap(8),
                  Row(
                    children: [
                      Expanded(
                        child: CommonText(
                          item.timeLabel,
                          fontSize: 14,
                          weight: FontWeight.w400,
                          color: AppColors.neutral700,
                          maxlines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(12),
                      CommonText(
                        item.actionLabel,
                        fontSize: 14,
                        weight: FontWeight.w500,
                        color: AppColors.accentPurple,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Gap(12),
            _NotificationGlyph(
              asset: item.iconAsset,
              background: item.iconBackground,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationGlyph extends StatelessWidget {
  const _NotificationGlyph({this.asset, this.background});

  static const double _size = 44;

  final String? asset;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final glyph = asset;
    if (glyph == null) {
      return SvgPicture.asset(
        AppSvgIcons.brandIcon,
        width: _size,
        height: _size,
      );
    }

    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Center(
        child: SvgPicture.asset(
          glyph,
          width: 20,
          height: 20,
          matchTextDirection: glyph == AppSvgIcons.notificationDeliveryIcon,
        ),
      ),
    );
  }
}
