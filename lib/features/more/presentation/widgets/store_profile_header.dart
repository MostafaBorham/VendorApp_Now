import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// Section: the store identity block at the top of the More screen.
///
/// Lays out the round store-logo placeholder beside the store name, rating
/// badge and store code, followed by the full-width store description.
/// The logo and star are placeholder assets rendered as-is — not redesigned.
class StoreProfileHeader extends StatelessWidget {
  const StoreProfileHeader({
    super.key,
    required this.storeName,
    required this.rating,
    required this.storeCode,
    required this.description,
  });

  final String storeName;
  final String rating;
  final String storeCode;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 20, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Round store-logo placeholder — rendered as-is.
              Container(
                padding: EdgeInsetsDirectional.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.neutral200),
                ),
                child: Image.asset("assets/icons/adidas.png"),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonText(
                      storeName,
                      fontSize: 22,
                      weight: FontWeight.w700,
                      color: AppColors.black,
                      maxlines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Gap(10),
                    Row(
                      children: [
                        _RatingBadge(rating: rating),
                        const Gap(10),
                        Flexible(
                          child: CommonText(
                            context.translate.storeCodeLabel(storeCode),
                            fontSize: 10,
                            weight: FontWeight.w400,
                            color: AppColors.neutral400,
                            maxlines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Gap(18),
          CommonText(
            description,
            fontSize: 12,
            weight: FontWeight.w400,
            color: AppColors.neutral600,
          ),
        ],
      ),
    );
  }
}

/// Lime→green gradient pill showing the store rating and a star.
class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final String rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd],
        ),
        borderRadius: BorderRadius.circular(48),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(AppSvgIcons.starIcon, width: 16, height: 16),
          const Gap(5),
          CommonText(
            rating,
            fontSize: 14,
            weight: FontWeight.w700,
            color: AppColors.white,
          ),
        ],
      ),
    );
  }
}
