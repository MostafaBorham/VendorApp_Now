import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

class StoreStatusCard extends StatelessWidget {
  const StoreStatusCard({
    super.key,
    required this.isActive,
    required this.onChanged,
    this.isLoading = false,
  });

  final bool isActive;
  final ValueChanged<bool> onChanged;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryAlpha10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CommonText(
            context.translate.storeStatusTitle,
            fontSize: 16,
            weight: FontWeight.w500,
            color: AppColors.neutral1200,
          ),
          const Spacer(),
          // Per the Figma AR/EN frames the switch and its Closed/Active labels
          // keep the same left-to-right order in both languages; only the title
          // swaps sides under RTL. Pin this group to LTR so it never mirrors,
          // while the outer Row still flips the title to the far side.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CommonText(
                  context.translate.storeStatusClosed,
                  fontSize: 14,
                  weight: FontWeight.w500,
                  color: isLoading || isActive
                      ? AppColors.neutral400
                      : AppColors.error,
                ),
                const SizedBox(width: 8),
                _StatusSwitch(
                  value: isActive,
                  onChanged: onChanged,
                  isLoading: isLoading,
                ),
                const SizedBox(width: 8),
                CommonText(
                  context.translate.storeStatusActive,
                  fontSize: 14,
                  weight: FontWeight.w500,
                  color: !isLoading && isActive
                      ? AppColors.primary500Main
                      : AppColors.neutral400,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSwitch extends StatelessWidget {
  const _StatusSwitch({
    required this.value,
    required this.onChanged,
    this.isLoading = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isLoading;

  static const Duration _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isLoading ? null : () => onChanged(!value),
      child: AnimatedContainer(
        duration: _duration,
        curve: Curves.easeInOut,
        width: 32,
        height: 16,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isLoading
              ? AppColors.neutral300
              : (value ? AppColors.primary500Main : AppColors.errorLight),
          borderRadius: BorderRadius.circular(16),
        ),
        child: AnimatedAlign(
          duration: _duration,
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: isLoading
                  ? AppColors.white
                  : (value ? AppColors.white : AppColors.error),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
