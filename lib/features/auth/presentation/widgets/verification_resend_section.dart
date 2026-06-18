import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class VerificationResendSection extends StatelessWidget {
  const VerificationResendSection({super.key, required this.onResendPressed});

  final VoidCallback onResendPressed;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          color: AppColors.black,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        children: [
          const TextSpan(text: "Didn't receive the code? "),
          const TextSpan(
            text: '( 30:00 ) ',
            style: TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.w600,
            ),
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: GestureDetector(
              onTap: onResendPressed,
              child: const Text(
                'Resend in',
                style: TextStyle(
                  color: AppColors.neutral600,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
