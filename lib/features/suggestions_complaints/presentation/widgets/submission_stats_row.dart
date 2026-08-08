import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../../domain/constants/complaint_status.dart';
import '../utils/submission_labels.dart';
import '../../domain/entities/vendor_complaint.dart';
import 'submission_status_badge.dart';

/// The three counters above the submissions list — one per status, resolved
/// first so it sits on the reading-direction start edge like the design.
///
/// ponytail: counts only what's been paged in; the complaints endpoint returns
/// no totals. Swap in server-side counts if the API grows them.
class SubmissionStatsRow extends StatelessWidget {
  const SubmissionStatsRow({super.key, required this.submissions});

  final List<VendorComplaint> submissions;

  @override
  Widget build(BuildContext context) {
    // No stretch needed: every card holds the same single-line content, so
    // they come out the same height.
    return Row(
      children: [
        for (final (index, status)
            in ComplaintStatus.values.reversed.indexed) ...[
          if (index > 0) const Gap(12),
          Expanded(
            child: _StatCard(
              status: status,
              count: submissions
                  .where((submission) => submission.status == status)
                  .length,
            ),
          ),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.status, required this.count});

  final ComplaintStatus status;
  final int count;

  static String _iconAsset(ComplaintStatus status) => switch (status) {
    ComplaintStatus.newSubmission => AppSvgIcons.submissionTimerIcon,
    ComplaintStatus.inReview => AppSvgIcons.submissionInReviewIcon,
    ComplaintStatus.resolved => AppSvgIcons.submissionResolvedIcon,
  };

  @override
  Widget build(BuildContext context) {
    final palette = submissionStatusPalette(status);

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: palette.surface,
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              _iconAsset(status),
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(palette.accent, BlendMode.srcIn),
            ),
          ),
          const Gap(4),
          CommonText(
            '$count',
            fontSize: 18,
            weight: FontWeight.w600,
            color: AppColors.neutral1200,
          ),
          const Gap(4),
          CommonText(
            status.label(context),
            fontSize: 10,
            weight: FontWeight.w500,
            // The design's neutral600 is ~3.4:1 against white — under WCAG AA's
            // 4.5:1 minimum for text this size.
            color: AppColors.neutral700,
            alignment: TextAlign.center,
            maxlines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
