import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../domain/constants/complaint_status.dart';
import '../utils/submission_labels.dart';

/// The colour pair each status is drawn with: [accent] tints the badge's dot,
/// label, counter icon and the stripe down a card's edge; [surface] fills the
/// badge and the counter's icon circle.
///
/// The design only covers "in review" and "resolved"; "new" reuses the app's
/// neutral greys.
({Color accent, Color surface}) submissionStatusPalette(
  ComplaintStatus status,
) => switch (status) {
  ComplaintStatus.newSubmission => (
    accent: AppColors.neutral600,
    surface: AppColors.neutral200,
  ),
  ComplaintStatus.inReview => (
    accent: AppColors.yellow500,
    surface: AppColors.yellowAlpha10,
  ),
  ComplaintStatus.resolved => (
    accent: AppColors.color_1ED29C,
    surface: AppColors.greenAlpha10,
  ),
};

class SubmissionStatusBadge extends StatelessWidget {
  const SubmissionStatusBadge({super.key, required this.status});

  final ComplaintStatus status;

  @override
  Widget build(BuildContext context) {
    final palette = submissionStatusPalette(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: palette.accent,
              shape: BoxShape.circle,
            ),
          ),
          const Gap(6),
          CommonText(
            status.label(context),
            fontSize: 12,
            weight: FontWeight.w500,
            color: palette.accent,
          ),
        ],
      ),
    );
  }
}
