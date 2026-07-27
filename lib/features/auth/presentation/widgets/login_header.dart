import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

import '../../../../core/theme/app_colors.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    // Sits 29px below the status bar and 18px above the white form card, and
    // shares the card's 18px side gutters. Hugging its content is what leaves
    // the card the design's 570px on a 844px screen.
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 29, 18, 18),
      child: Column(
        children: [
          Image.asset(
            'assets/icons/logo1.png',
            width: 145,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 16),
          Text(
            context.translate.loginTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.headerText,
              fontSize: 32,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.translate.loginSubtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.headerText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
