import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Pale-red secondary action button, paired with the green
/// [PrimaryActionButton] for reject/rejection choices.
class RejectButton extends StatelessWidget {
  const RejectButton({
    super.key,
    required this.label,
    this.onPressed,
    this.height = 54,
    this.borderRadius = 14,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.errorLight,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: CommonText(
          label,
          fontSize: 16,
          weight: FontWeight.w700,
          color: AppColors.error,
        ),
      ),
    );
  }
}
