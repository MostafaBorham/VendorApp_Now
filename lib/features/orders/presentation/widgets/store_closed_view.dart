import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

class StoreClosedView extends StatelessWidget {
  const StoreClosedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(AppSvgIcons.storeClosedIcon),
            const Gap(28),
            CommonText(
              context.translate.storeClosedTitle,
              fontSize: 24,
              weight: FontWeight.w600,
              color: AppColors.neutral1200,
            ),
            const Gap(16),
            CommonText(
              context.translate.storeClosedBody,
              fontSize: 16,
              weight: FontWeight.w500,
              color: AppColors.neutral600,
              alignment: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
