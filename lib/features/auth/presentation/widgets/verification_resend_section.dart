import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';

import '../../../../core/theme/app_colors.dart';

class VerificationResendSection extends StatelessWidget {
  const VerificationResendSection({
    super.key,
    required this.onResendPressed,
    this.remainingSeconds = 0,
  });

  final VoidCallback onResendPressed;

  /// Seconds left before another code may be requested. While greater than
  /// zero the resend action is disabled and the timer counts down.
  final int remainingSeconds;

  bool get _canResend => remainingSeconds <= 0;

  String get _formattedCountdown {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppTextStyles.style14Medium.copyWith(color: AppColors.black),
        children: [
          TextSpan(text: context.translate.verificationResendQuestion),
          const TextSpan(
            text: '( ',
            style: TextStyle(
              color: AppColors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(
            text: _formattedCountdown,
            style: TextStyle(color: counterColor, fontWeight: FontWeight.w600),
          ),
          const TextSpan(
            text: ' )',
            style: TextStyle(
              color: AppColors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: GestureDetector(
              onTap: _canResend ? onResendPressed : null,
              child: Text(
                context.translate.verificationResendIn,
                style: AppTextStyles.style14Medium.copyWith(
                  color: _canResend
                      ? AppColors.primary500Main
                      : AppColors.buttonDisabled,
                  decoration: TextDecoration.underline,
                  decorationColor: _canResend
                      ? AppColors.primary500Main
                      : AppColors.buttonDisabled,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color get counterColor {
    return switch (remainingSeconds) {
      <= 20 => AppColors.danger,
      <= 30 => AppColors.secondaryLime,
      _ => AppColors.primary500Main,
    };
  }
}
