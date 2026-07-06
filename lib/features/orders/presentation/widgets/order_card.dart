import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

/// Shared shell for every order card: a white, rounded, softly shadowed
/// container. The card-specific content (timer, info, action buttons) is
/// supplied through [child].
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.neutral100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: child,
    );
  }
}
