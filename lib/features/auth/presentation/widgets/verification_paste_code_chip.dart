import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

import '../../../../core/theme/app_colors.dart';

class VerificationPasteCodeChip extends StatelessWidget {
  const VerificationPasteCodeChip({
    super.key,
    required this.onPressed,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE3E8E4),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.content_paste_rounded,
              size: 15,
              color: AppColors.green,
            ),
            const SizedBox(width: 6),
            Text(
              context.translate.verificationPasteCode,
              style: const TextStyle(
                color: AppColors.green,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
