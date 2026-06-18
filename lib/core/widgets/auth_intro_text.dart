import 'package:flutter/material.dart';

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
          style: TextStyle(
            color: AppColors.black,
            fontSize: titleSize,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          width: width,
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: descriptionSize,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: AppColors.mutedText,
            ),
          ),
        ),
        SizedBox(height: bottomSpacing),
      ],
    );
  }
}
