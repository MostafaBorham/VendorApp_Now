import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

class SkeletonSectionHeader extends StatelessWidget {
  const SkeletonSectionHeader({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return CommonText(
      label,
      fontSize: 16,
      weight: FontWeight.w700,
      color: AppColors.neutral1200,
    );
  }
}
