import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

import '../../../../core/theme/app_colors.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      children: [
        Image.asset('assets/icons/logo1.png', width: 150, fit: BoxFit.contain),
        const SizedBox(height: 18),
        Text(
          context.translate.loginTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.headerText,
            fontSize: 32,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.translate.loginSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.headerText,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
