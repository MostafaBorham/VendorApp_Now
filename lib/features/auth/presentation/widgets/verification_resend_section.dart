import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';

import '../../../../core/theme/app_colors.dart';

class VerificationResendSection extends StatelessWidget {
  const VerificationResendSection({super.key, required this.onResendPressed});

  final VoidCallback onResendPressed;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: AppTextStyles.style14Medium.copyWith(
          color: AppColors.black
        ),
        children: [
          const TextSpan(text: "Didn't receive the code? "),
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
              color: AppColors.success,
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
              child:  Text(
                ' Resend in',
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
