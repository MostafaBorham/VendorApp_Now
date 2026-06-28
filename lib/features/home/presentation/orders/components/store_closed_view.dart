import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// Section: the empty state shown while the store is closed.
///
/// Centres an illustration above a heading and an explanatory paragraph. The
/// illustration is a placeholder asset and is rendered as-is, not redesigned.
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
            // Illustration placeholder only — not redesigned per spec.
            SvgPicture.asset(AppSvgIcons.storeClosedIcon),
            const Gap(28),
            const CommonText(
              'Your Store Is Currently Closed.',
              fontSize: 24,
              weight: FontWeight.w600,
              color: AppColors.neutral1200,
            ),
            const Gap(16),
            const CommonText(
              'You Will Not Be Able To Receive Any New Customer Orders While '
              'The Store Status Is "Closed." Please Activate The "Store Status" '
              'Button At The Top To Start Receiving Orders Immediately.',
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
