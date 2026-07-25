import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../data/models/vendor_complaint.dart';
import '../../domain/constants/complaint_submission_type.dart';
import 'submission_status_badge.dart';

/// Section: one row on the "My Submissions" list — the reference and status
/// alongside the submission type, a short message preview, and the date.
class SubmissionCard extends StatelessWidget {
  const SubmissionCard({super.key, required this.submission, this.onTap});

  final VendorComplaint submission;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final createdAt = submission.createdAt;
    final locale = Localizations.localeOf(context).toString();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.neutral200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: CommonText(
                    submission.reference,
                    fontSize: 15,
                    weight: FontWeight.w700,
                    color: AppColors.neutral1200,
                  ),
                ),
                SubmissionStatusBadge(status: submission.status),
              ],
            ),
            const Gap(6),
            CommonText(
              submission.type.label(context),
              fontSize: 13,
              weight: FontWeight.w500,
              color: AppColors.primary500Main,
            ),
            const Gap(10),
            CommonText(
              submission.message,
              fontSize: 14,
              weight: FontWeight.w400,
              color: AppColors.neutral600,
              maxlines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (createdAt != null) ...[
              const Gap(10),
              CommonText(
                DateFormat.yMMMd(locale).add_jm().format(createdAt),
                fontSize: 12,
                weight: FontWeight.w500,
                color: AppColors.neutral400,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
