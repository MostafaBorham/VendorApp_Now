import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

class AvailabilityToggle extends StatelessWidget {
  const AvailabilityToggle({
    super.key,
    required this.isAvailable,
    required this.onChanged,
  });

  final bool isAvailable;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final notAvailableLabel = context.translate.productNotAvailable;
    final availableLabel = context.translate.productAvailable;

    return Semantics(
      toggled: isAvailable,
      button: true,
      label: isAvailable ? availableLabel : notAvailableLabel,
      onTap: () => onChanged(!isAvailable),
      excludeSemantics: true,
      // The whole row (labels included) is now a real tap target, not just
      // the 44x24 pill — and the vertical padding brings the tappable
      // height up to the ~48dp minimum recommended touch target size.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!isAvailable),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              CommonText(
                notAvailableLabel,
                fontSize: 14,
                weight: FontWeight.w500,
                color: isAvailable
                    ? AppColors.neutral400
                    : AppColors.notAvailColor,
              ),
              const Gap(10),
              _PillSwitch(value: isAvailable, onChanged: onChanged),
              const Gap(10),
              CommonText(
                availableLabel,
                fontSize: 14,
                weight: FontWeight.w500,
                color: isAvailable
                    ? AppColors.primary500Main
                    : AppColors.neutral400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillSwitch extends StatelessWidget {
  const _PillSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  static const Duration _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: _duration,
        curve: Curves.easeInOut,
        width: 44,
        height: 24,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? AppColors.primary500Main : AppColors.errorLight,
          borderRadius: BorderRadius.circular(24),
        ),
        child: AnimatedAlign(
          duration: _duration,
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: value ? AppColors.white : AppColors.notAvailColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
