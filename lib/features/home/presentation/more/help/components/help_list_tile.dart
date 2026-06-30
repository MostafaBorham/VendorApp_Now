import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// A Help Center entry row: title, muted subtitle and a trailing chevron.
///
/// Unlike the More menu rows, these have no leading icon.
class HelpListTile extends StatelessWidget {
  const HelpListTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonText(
                    title,
                    fontSize: 16,
                    weight: FontWeight.w700,
                    color: AppColors.neutral1200,
                  ),
                  const Gap(6),
                  CommonText(
                    subtitle,
                    fontSize: 12,
                    weight: FontWeight.w400,
                    color: AppColors.neutral400,
                    maxlines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Gap(8),
            SvgPicture.asset(AppSvgIcons.arrowRightIcon, width: 16, height: 16),
          ],
        ),
      ),
    );
  }
}
