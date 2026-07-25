import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// A SAR amount prefixed with the Saudi Riyal symbol, e.g. `﷼ 5,043`.
///
/// Formats [amount] (thousands separator, no unnecessary trailing zeros) at
/// render time — the model layer only ever carries plain numbers, so this is
/// the single place that turns one into display text.
///
/// The symbol is rendered from `assets/icons/riyal.svg`. By default it keeps
/// the asset's own colour; set [tintSymbol] to recolour it to [color] (used for
/// discounted, red prices so the glyph matches the figure).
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

  static final NumberFormat _format = NumberFormat('#,##0.##');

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
        SvgPicture.asset(
          AppSvgIcons.riyalIcon,
          height: symbolHeight,
          // Preserve the glyph's 18:20 aspect ratio.
          width: symbolHeight * 0.9,
          colorFilter: tintSymbol
              ? ColorFilter.mode(color, BlendMode.srcIn)
              : null,
        ),
        const Gap(3),
        CommonText(
          _format.format(amount),
          fontSize: amountFontSize,
          weight: weight,
          color: color,
        ),
      ],
    );
  }
}
