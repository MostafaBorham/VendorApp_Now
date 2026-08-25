import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/entities/vendor_notification.dart';

Map<String, List<VendorNotification>> groupNotificationsByDay(
  BuildContext context,
  List<VendorNotification> notifications,
) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final locale = Localizations.localeOf(context).toString();

  final String todayLabel = context.translate.notificationsToday;
  final String yesterdayLabel = context.translate.notificationsYesterday;

  final result = <String, List<VendorNotification>>{};

  for (final notification in notifications) {
    final date = notification.createdAt;
    final notificationDay = DateTime(date.year, date.month, date.day);

    String key;
    if (notificationDay == today) {
      key = todayLabel;
    } else if (notificationDay == yesterday) {
      key = yesterdayLabel;
    } else {
      key = formatDayDate(date, locale);
    }

    result.putIfAbsent(key, () => <VendorNotification>[]).add(notification);
  }

  return result;
}

String formatDayDate(DateTime date, String locale) {
  final now = DateTime.now();
  final dateDay = DateTime(date.year, date.month, date.day);
  final nowDay = DateTime(now.year, now.month, now.day);
  final difference = nowDay.difference(dateDay).inDays;

  if (difference < 7) {
    return DateFormat.EEEE(locale).format(date);
  }
  return DateFormat.yMd(locale).format(date);
}
