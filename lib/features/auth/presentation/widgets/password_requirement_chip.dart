import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class PasswordRequirementChip extends StatelessWidget {
  const PasswordRequirementChip({
    super.key,
    required this.label,
    this.isSatisfied = false,
  });

  final String label;
  final bool? isSatisfied;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSatisfied != null
            ? (isSatisfied!
                  ? AppColors.color_1ED29C.withValues(alpha: 0.2)
                  : AppColors.error.withValues(alpha: 0.2))
            : AppColors.neutral600.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isSatisfied != null
              ? (isSatisfied!
                    ? AppColors.color_1ED29C.withValues(alpha: 0.2)
                    : AppColors.error.withValues(alpha: 0.2))
              : AppColors.neutral600.withValues(alpha: 0.2),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSatisfied != null
              ? (isSatisfied! ? AppColors.color_1ED29C : AppColors.error)
              : AppColors.neutral600,
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
