import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PrimaryActionButton extends StatelessWidget {
  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.isEnabled,
    required this.onPressed,
    this.isLoading = false,
    this.height = 40,
    this.borderRadius = 7,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w500,
  });

  final String label;
  final bool isEnabled;
  final VoidCallback onPressed;
  final bool isLoading;
  final double height;
  final double borderRadius;
  final double fontSize;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isEnabled && !isLoading ? onPressed : null,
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
            color: isEnabled && !isLoading ? null : AppColors.buttonDisabled,
            gradient: isEnabled && !isLoading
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
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.white,
                      ),
                    ),
                  )
                : Text(
                    label,
                    style: TextStyle(
                      fontSize: fontSize,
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
