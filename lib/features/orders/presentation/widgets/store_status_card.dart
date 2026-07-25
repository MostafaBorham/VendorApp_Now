import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Section: the store status card sitting beneath the header.
///
/// A pale green card with a "Store Status" label and a labelled pill switch.
/// The active side is emphasised with colour while the inactive side is muted:
///  - off → "Closed" is red, light track, red thumb on the left.
///  - on  → "Active" is green, green track, white thumb on the right.
///
/// [isLoading] covers the window before the vendor's real open/closed flag
/// has arrived from the backend: [isActive] is meaningless then (it's just
/// its caller's placeholder default), so asserting either colour would show
/// the vendor a status that isn't actually confirmed yet — the switch is
/// muted and inert instead until the real value lands.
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: AppColors.surfaceGreenLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CommonText(
            context.translate.storeStatusTitle,
            fontSize: 18,
            weight: FontWeight.w700,
            color: AppColors.neutral1200,
          ),
          const Spacer(),
          CommonText(
            context.translate.storeStatusClosed,
            fontSize: 15,
            weight: FontWeight.w700,
            color: isLoading || isActive
                ? AppColors.neutral400
                : AppColors.error,
          ),
          const SizedBox(width: 10),
          _StatusSwitch(
            value: isActive,
            onChanged: onChanged,
            isLoading: isLoading,
          ),
          const SizedBox(width: 10),
          CommonText(
            context.translate.storeStatusActive,
            fontSize: 15,
            weight: FontWeight.w700,
            color: !isLoading && isActive
                ? AppColors.primary500Main
                : AppColors.neutral400,
          ),
        ],
      ),
    );
  }
}

/// A compact iOS-style pill switch with explicit colours per state so it
/// matches the design exactly (44x24 track, 18px thumb).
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
      // Not yet confirmed by the backend — nothing to toggle from yet.
      onTap: isLoading ? null : () => onChanged(!value),
      child: AnimatedContainer(
        duration: _duration,
        curve: Curves.easeInOut,
        width: 44,
        height: 24,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: isLoading
              ? AppColors.neutral300
              : (value ? AppColors.primary500Main : AppColors.errorLight),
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
