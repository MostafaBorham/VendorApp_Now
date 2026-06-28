import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.isEnabled,
    required this.onPressed,
    this.height = 40,
    this.borderRadius = 7,
    this.fontWeight = FontWeight.w500,
  });

  final String label;
  final bool isEnabled;
  final VoidCallback onPressed;
  final double height;
  final double borderRadius;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: AppColors.buttonDisabled,
          foregroundColor: AppColors.white,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            color: isEnabled ? null : AppColors.buttonDisabled,
            gradient: isEnabled
                ? const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      AppColors.buttonGradientStart,
                      AppColors.buttonGradientEnd,
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: fontWeight,
                color: isEnabled
                    ? AppColors.white
                    : AppColors.buttonDisabledForeground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
