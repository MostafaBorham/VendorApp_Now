import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/entities/vendor_notification.dart';
import 'package:nowdelivery_vendor_app/features/notifications/presentation/widgets/notification_card.dart';

import '../helpers/notifications_list_helpers.dart';
import 'load_more_indicator.dart';

class NotificationsBody extends StatelessWidget {
  const NotificationsBody({
    super.key,
    required this.items,
    required this.hasMore,
    required this.isLoadingMore,
    required this.scrollController,
    required this.onTap,
    required this.onLongPress,
    required this.onRetry,
  });

  final List<VendorNotification> items;
  final bool hasMore;
  final bool isLoadingMore;
  final ScrollController scrollController;
  final ValueChanged<NotificationItem> onTap;
  final ValueChanged<NotificationItem> onLongPress;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final groups = groupNotificationsByDay(context, items);
    final children = <Widget>[];

    final sortedKeys = groups.keys.toList()
      ..sort((a, b) {
        final listA = groups[a]!;
        final listB = groups[b]!;
        final dateA = listA.isEmpty ? DateTime.now() : listA.first.createdAt;
        final dateB = listB.isEmpty ? DateTime.now() : listB.first.createdAt;
        return dateB.compareTo(dateA);
      });

    for (final key in sortedKeys) {
      final group = groups[key]!;
      children.add(
        CommonText(
          key,
          fontSize: 16,
          weight: FontWeight.w700,
          color: AppColors.neutral1200,
        ),
      );
      for (var i = 0; i < group.length; i++) {
        final notification = group[i];
        final item = NotificationItem.fromVendorNotification(
          context,
          notification,
        );
        children.add(const Gap(12));
        children.add(
          NotificationCard(
            item: item,
            onTap: () => onTap(item),
            onLongPress: () => onLongPress(item),
          ),
        );
        if (i == group.length - 1) {
          children.add(const Gap(18));
        }
      }
    }

    if (isLoadingMore) {
      children.add(const LoadMoreIndicator());
      children.add(const Gap(18));
    }

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
      children: children,
    );
  }
}
