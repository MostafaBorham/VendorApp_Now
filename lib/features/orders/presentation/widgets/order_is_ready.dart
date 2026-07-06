import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

class OrderDetailsIsReadyNotify extends StatelessWidget {
  const OrderDetailsIsReadyNotify({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      padding: EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary500Main.withValues(alpha: 0.1),
        borderRadius: BorderRadiusDirectional.circular(6),
      ),
      child: CommonText(
        context.translate.orderIsReady,
        fontSize: 12,
        weight: FontWeight.w500,
        color: AppColors.primary500Main,
      ),
    );
  }
}
