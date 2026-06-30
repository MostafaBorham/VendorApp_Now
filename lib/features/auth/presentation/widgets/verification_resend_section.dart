import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';

import '../../../../core/theme/app_colors.dart';

class VerificationResendSection extends StatelessWidget {
  const VerificationResendSection({super.key, required this.onResendPressed});

  final VoidCallback onResendPressed;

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
          const TextSpan(
            text: '30:00',
            style: TextStyle(
              color: AppColors.primary500Main,
              fontWeight: FontWeight.w600,
            ),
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
              onTap: onResendPressed,
              child: Text(
                context.translate.verificationResendIn,
                style: AppTextStyles.style14Medium.copyWith(
                  color: AppColors.buttonDisabled,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.buttonDisabled,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
