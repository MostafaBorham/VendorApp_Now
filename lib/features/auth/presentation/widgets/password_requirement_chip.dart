import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class PasswordRequirementChip extends StatelessWidget {
  const PasswordRequirementChip({
    super.key,
    required this.label,
    this.isSatisfied = false,
  });

  final String label;
  final bool isSatisfied;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSatisfied ? const Color(0xFFE7F4E8) : const Color(0xFFE9E9E9),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSatisfied ? AppColors.success : AppColors.neutral600,
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
