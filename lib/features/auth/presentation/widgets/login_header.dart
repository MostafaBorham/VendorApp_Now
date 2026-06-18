import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          'assets/icons/logo1.png',
          width: 150,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 18),
        const Text(
          'Log In',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.headerText,
            fontSize: 32,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Please Log In To Activate Your Connection '
            'Status And Start Receiving Orders.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.headerText,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
