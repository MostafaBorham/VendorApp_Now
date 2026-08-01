import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Shared money format for Riyal amounts: thousands separators, up to 2 dp.
final NumberFormat kPriceFormat = NumberFormat('#,##0.##');

class RiyalPrice extends StatelessWidget {
  const RiyalPrice({
    super.key,
    required this.amount,
    this.color = AppColors.neutral1200,
    this.amountFontSize = 20,
    this.symbolHeight = 20,
    this.weight = FontWeight.w500,
    this.tintSymbol = false,
  });

  final double amount;
  final Color color;
  final double amountFontSize;
  final double symbolHeight;
  final FontWeight weight;
  final bool tintSymbol;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CommonText(
          kPriceFormat.format(amount),
          fontSize: amountFontSize,
          weight: weight,
          color: color,
        ),
        const Gap(3),
        SvgPicture.asset(
          AppSvgIcons.riyalIcon,
          height: symbolHeight,
          // Preserve the glyph's 18:20 aspect ratio.
          width: symbolHeight * 0.9,
          colorFilter: tintSymbol
              ? ColorFilter.mode(color, BlendMode.srcIn)
              : null,
        ),
      ],
    );
  }
}
