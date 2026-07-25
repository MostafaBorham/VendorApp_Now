import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../domain/constants/complaint_status.dart';

/// Status pill on a "My Submissions" card/detail view — mirrors
/// `OrderHistoryBadge`'s dot + label shape, extended to the three
/// complaint/suggestion lifecycle states:
///  - new       → muted grey (just submitted, nothing to flag yet).
///  - in review → amber (support is looking at it).
///  - resolved  → green (done).
class SubmissionStatusBadge extends StatelessWidget {
  const SubmissionStatusBadge({super.key, required this.status});

  final ComplaintStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color dotColor, Color background) = switch (status) {
      ComplaintStatus.newSubmission => (AppColors.neutral600, AppColors.neutral200),
      ComplaintStatus.inReview => (AppColors.warning, Color(0x1FF0B316)),
      ComplaintStatus.resolved => (AppColors.primaryGreen, AppColors.surfaceGreenLight),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const Gap(6),
          CommonText(
            status.label(context),
            fontSize: 13,
            weight: FontWeight.w600,
            color: dotColor,
          ),
        ],
      ),
    );
  }
}
