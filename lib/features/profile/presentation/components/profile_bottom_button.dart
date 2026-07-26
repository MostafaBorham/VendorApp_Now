import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Section: the flat green full-width action button pinned to the bottom of the
/// profile screens ("Edit Profile" / "Save Changes").
class ProfileBottomButton extends StatelessWidget {
  const ProfileBottomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onPressed;

  /// Swaps the label for a spinner and disables tapping — for the "Save
  /// Changes" button while an update request is in flight.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.primary500Main,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? Semantics(
                label: label,
                value: 'Loading',
                child: const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                ),
              )
            : CommonText(
                label,
                fontSize: 18,
                weight: FontWeight.w500,
                color: AppColors.white,
              ),
      ),
    );
  }
}
