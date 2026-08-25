import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:svg_flutter/svg.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

class NotificationsEmptyState extends StatelessWidget {
  const NotificationsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  AppSvgIcons.notificationsIcon,
                  width: 96,
                  height: 96,
                  colorFilter: ColorFilter.mode(
                    AppColors.neutral300,
                    BlendMode.srcIn,
                  ),
                ),
                const Gap(16),
                CommonText(
                  context.translate.notificationsEmptyTitle,
                  fontSize: 18,
                  weight: FontWeight.w700,
                  color: AppColors.neutral1200,
                ),
                const Gap(8),
                CommonText(
                  context.translate.notificationsEmptySubtitle,
                  fontSize: 14,
                  weight: FontWeight.w400,
                  color: AppColors.neutral700,
                  alignment: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
