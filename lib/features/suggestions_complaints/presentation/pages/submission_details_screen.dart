import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../data/models/vendor_complaint.dart';
import '../../domain/constants/complaint_submission_type.dart';
import '../widgets/submission_status_badge.dart';

/// Screen: the full detail of one previously submitted suggestion/complaint
/// — its reference, type, status, the vendor's own message in full, and
/// support's reply once there is one.
///
/// Purely presentational — the "My Submissions" list already fetched
/// everything this screen shows, so opening it never issues its own network
/// call.
class SubmissionDetailsScreen extends StatelessWidget {
  const SubmissionDetailsScreen({super.key, required this.submission});

  final VendorComplaint submission;

  @override
  Widget build(BuildContext context) {
    final createdAt = submission.createdAt;
    final locale = Localizations.localeOf(context).toString();
    final adminNote = submission.adminNote;

    return Scaffold(
      appBar: CommonAppBarWithBackButton(title: context.translate.submissionDetailsTitle),
      backgroundColor: AppColors.white,
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Row(
            children: [
              Expanded(
                child: CommonText(
                  submission.reference,
                  fontSize: 18,
                  weight: FontWeight.w700,
                  color: AppColors.neutral1200,
                ),
              ),
              SubmissionStatusBadge(status: submission.status),
            ],
          ),
          const Gap(8),
          CommonText(
            submission.type.label(context),
            fontSize: 14,
            weight: FontWeight.w500,
            color: AppColors.primary500Main,
          ),
          if (createdAt != null) ...[
            const Gap(4),
            CommonText(
              '${context.translate.submissionDateLabel}: '
              '${DateFormat.yMMMd(locale).add_jm().format(createdAt)}',
              fontSize: 13,
              weight: FontWeight.w400,
              color: AppColors.neutral500,
            ),
          ],
          const Gap(24),
          CommonText(
            context.translate.submissionMessageLabel,
            fontSize: 16,
            weight: FontWeight.w600,
            color: AppColors.black,
          ),
          const Gap(10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.neutral300),
            ),
            child: CommonText(
              submission.message,
              fontSize: 15,
              weight: FontWeight.w400,
              color: AppColors.neutral1000,
            ),
          ),
          const Gap(24),
          CommonText(
            context.translate.submissionReplyLabel,
            fontSize: 16,
            weight: FontWeight.w600,
            color: AppColors.black,
          ),
          const Gap(10),
          if (adminNote != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceGreenLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary500Main.withValues(alpha: 0.3)),
              ),
              child: CommonText(
                adminNote,
                fontSize: 15,
                weight: FontWeight.w400,
                color: AppColors.neutral1000,
              ),
            )
          else
            CommonText(
              context.translate.submissionNoReplyYet,
              fontSize: 14,
              weight: FontWeight.w400,
              color: AppColors.neutral500,
            ),
        ],
      ),
    );
  }
}
