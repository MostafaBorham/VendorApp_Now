import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// A single label/value pair inside the read-only profile info card.
class ProfileInfoRow extends StatelessWidget {
  const ProfileInfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          label,
          fontSize: 16,
          weight: FontWeight.w500,
          color: AppColors.neutral600,
        ),
        const Gap(4),
        CommonText(
          value,
          fontSize: 14,
          weight: FontWeight.w500,
          color: AppColors.neutral1200,
          maxlines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
