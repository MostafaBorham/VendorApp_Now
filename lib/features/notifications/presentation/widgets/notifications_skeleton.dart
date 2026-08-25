import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

import 'skeleton_notification_card.dart';
import 'skeleton_section_header.dart';

class NotificationsSkeleton extends StatelessWidget {
  const NotificationsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
        children: [
          SkeletonSectionHeader(label: context.translate.notificationsToday),
          const Gap(12),
          const SkeletonNotificationCard(),
          const Gap(12),
          const SkeletonNotificationCard(),
          const Gap(18),
          SkeletonSectionHeader(
            label: context.translate.notificationsYesterday,
          ),
          const Gap(12),
          const SkeletonNotificationCard(),
          const Gap(12),
          const SkeletonNotificationCard(),
          const Gap(12),
          const SkeletonNotificationCard(),
        ],
      ),
    );
  }
}
