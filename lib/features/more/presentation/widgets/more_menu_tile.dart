import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/core/widgets/reversed.dart';
import 'package:svg_flutter/svg.dart';

/// A single tappable row in the More menu list.
///
/// Shows a leading icon (a placeholder SVG that already carries its own tinted
/// circular background), a title with a muted subtitle, an optional trailing
/// value (e.g. the selected language) and a trailing chevron. Pass
/// [isDestructive] to colour the title red — used by the "Log Out" row.
class MoreMenuTile extends StatelessWidget {
  const MoreMenuTile({
    super.key,
    required this.iconAsset,
    required this.title,
    required this.subtitle,
    this.trailingValue,
    this.isDestructive = false,
    this.onTap,
  });

  final String iconAsset;
  final String title;
  final String subtitle;
  final String? trailingValue;
  final bool isDestructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: [
            // Leading icon placeholder — rendered as-is, not redesigned.
            SvgPicture.asset(iconAsset, width: 48, height: 48),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonText(
                    title,
                    fontSize: 16,
                    weight: FontWeight.w700,
                    color: isDestructive
                        ? AppColors.danger
                        : AppColors.neutral1200,
                  ),
                  const Gap(4),
                  CommonText(
                    subtitle,
                    fontSize: 10,
                    weight: FontWeight.w500,
                    // neutral400 is ~2:1 contrast against white — well under
                    // WCAG AA's 4.5:1 minimum for text this size.
                    color: AppColors.neutral700,
                    maxlines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (trailingValue != null) ...[
              const Gap(12),
              CommonText(
                trailingValue!,
                fontSize: 14,
                weight: FontWeight.w400,
                color: AppColors.neutral1200,
              ),
            ],
            const Gap(12),
            ReverseWidget(
              child: SvgPicture.asset(
                AppSvgIcons.arrowRightIcon,
                width: 16,
                height: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
