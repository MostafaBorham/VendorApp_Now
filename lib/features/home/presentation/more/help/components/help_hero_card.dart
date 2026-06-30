import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Section: the green hero banner under the Help Center header.
///
/// Uses the same brand green as the header (`#4BB749`) so it reads as a
/// continuation of it, with rounded bottom corners.
class HelpHeroCard extends StatelessWidget {
  const HelpHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
      decoration: const BoxDecoration(
        color: AppColors.primary500Main,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CommonText(
            context.translate.helpHeroTitle,
            fontSize: 24,
            weight: FontWeight.w700,
            color: AppColors.white,
            alignment: TextAlign.center,
          ),
          const Gap(10),
          CommonText(
            context.translate.helpHeroSubtitle,
            fontSize: 14,
            weight: FontWeight.w400,
            color: AppColors.headerText,
            alignment: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
