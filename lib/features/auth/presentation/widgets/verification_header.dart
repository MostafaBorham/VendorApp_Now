import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';

import '../../../../core/theme/app_colors.dart';

/// Title + "we sent a code to the vendor's email" line with an inline
/// "change email" action, shown at the top of the verification screen.
class VerificationHeader extends StatelessWidget {
  const VerificationHeader({
    super.key,
    required this.email,
    required this.onChangeEmail,
  });

  final String email;
  final VoidCallback onChangeEmail;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          context.translate.verificationTitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.style28Bold,
        ),
        const SizedBox(height: 15),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: AppTextStyles.style16Medium.copyWith(
              color: AppColors.buttonDisabled,
            ),
            children: [
              TextSpan(
                text: context.translate.verificationCodeSentTo(
                  email.isEmpty ? 'vendor@example.com' : email,
                ),
              ),
              TextSpan(
                text: context.translate.verificationChangeEmail,
                style: AppTextStyles.style16Medium.copyWith(
                  color: AppColors.buttonGradientEnd,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.primary500Main,
                ),
                recognizer: TapGestureRecognizer()..onTap = onChangeEmail,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
