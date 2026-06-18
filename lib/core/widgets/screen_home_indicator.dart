import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ScreenHomeIndicator extends StatelessWidget {
  const ScreenHomeIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 108,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}
