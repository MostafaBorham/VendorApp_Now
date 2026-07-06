import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';

import '../theme/app_colors.dart';

class AuthIntroText extends StatelessWidget {
  const AuthIntroText({
    super.key,
    required this.title,
    required this.description,
    this.width = 255,
    this.titleSize = 20,
    this.descriptionSize = 13,
    this.bottomSpacing = 22,
  });

  final String title;
  final String description;
  final double width;
  final double titleSize;
  final double descriptionSize;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.style28Bold,
        ),
        const SizedBox(height: 15),
        Text(
          description,
          textAlign: TextAlign.center,
          style: AppTextStyles.style16Medium.copyWith(
            color: AppColors.buttonDisabled,
          ),
        ),
        SizedBox(height: bottomSpacing),
      ],
    );
  }
}
