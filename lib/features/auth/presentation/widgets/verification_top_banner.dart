import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class VerificationTopBanner extends StatelessWidget {
  const VerificationTopBanner({super.key, required this.onBackPressed});

  final VoidCallback onBackPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.buttonGradientEnd,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            left: 34,
            bottom: -4,
            child: Text(
              'W',
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w800,
                color: Color(0x20FFFFFF),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(top: 8),
              width: 33,
              height: 33,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.neutral200),
                ),
              ),
              child: IconButton(
                onPressed: onBackPressed,
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 14,
                  color: AppColors.success,
                ),
                padding: EdgeInsets.zero,
                splashRadius: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
