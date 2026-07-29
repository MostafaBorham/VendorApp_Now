import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../widgets/notification_card.dart';

/// Notifications list, grouped by day. UI only — the cards below are the
/// design's sample content until a notifications endpoint exists.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CommonAppBarWithBackButton(
        title: context.translate.notificationsTitle,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _DaySection(
            title: context.translate.notificationsToday,
            items: _todayItems,
          ),
          const Gap(18),
          _DaySection(
            title: context.translate.notificationsYesterday,
            items: _yesterdayItems,
          ),
        ],
      ),
    );
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({required this.title, required this.items});

  final String title;
  final List<NotificationItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          title,
          fontSize: 16,
          weight: FontWeight.w700,
          color: AppColors.neutral1200,
        ),
        for (final item in items) ...[
          const Gap(12),
          NotificationCard(item: item),
        ],
      ],
    );
  }
}

// ponytail: the design's sample notifications, hardcoded — delete the two lists
// when the API lands and feed the same cards from its payload.
const List<NotificationItem> _todayItems = [
  NotificationItem(
    title: 'اطلب التوصيل',
    body: 'طلب البقالة الخاص بك رقم 9821 في الطريق. الوصول المتوقع: خلال 15 دقيقة.',
    actionLabel: 'تتبع الطلب',
    timeLabel: 'الآن',
    iconAsset: AppSvgIcons.notificationDeliveryIcon,
    iconBackground: AppColors.secondary100,
  ),
  NotificationItem(
    title: 'مكافآت يومية',
    body: 'وجودك يسعدنا، ونقاطك اليومية جاهزة بانتظارك. اضغطي هنا واستلميها الآن!',
    actionLabel: 'استلام النقاط',
    timeLabel: 'الآن',
    iconAsset: AppSvgIcons.notificationGiftIcon,
    iconBackground: AppColors.purpleAlpha10,
  ),
];

const List<NotificationItem> _yesterdayItems = [
  NotificationItem(
    title: 'تخفيضات سريعة',
    body: 'خصم 30% على جميع الفواكه الطازجة والمنتجات المنزلية العضوية.',
    actionLabel: 'تسوق الآن',
    timeLabel: 'صالح حتى 8 يناير',
    iconAsset: AppSvgIcons.notificationDiscountIcon,
    iconBackground: AppColors.secondary100,
  ),
  NotificationItem(
    title: 'تخفيضات متجر بانده',
    body: 'خصم 30% على جميع الفواكه الطازجة والمنتجات المنزلية العضوية.',
    actionLabel: 'تسوق الآن',
    timeLabel: 'صالح حتى 8 يناير',
    isUnread: false,
  ),
  NotificationItem(
    title: 'مركز قصر الاميرات',
    body: 'حضرتك يفندم هتنورينا في المركز امتي',
    actionLabel: 'دردش الآن',
    timeLabel: '2026/5/20',
    iconAsset: AppSvgIcons.notificationMessagesIcon,
    iconBackground: AppColors.greenAlpha10,
  ),
  NotificationItem(
    title: 'تخفيضات متجر بانده',
    body: 'خصم 30% على جميع الفواكه الطازجة والمنتجات المنزلية العضوية.',
    actionLabel: 'تسوق الآن',
    timeLabel: 'صالح حتى 8 يناير',
    isUnread: false,
  ),
];
