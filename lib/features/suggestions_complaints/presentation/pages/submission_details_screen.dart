import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../../domain/models/vendor_complaint.dart';
import '../../domain/constants/complaint_submission_type.dart';
import '../widgets/submission_status_badge.dart';

class SubmissionDetailsScreen extends StatelessWidget {
  const SubmissionDetailsScreen({super.key, required this.submission});

  final VendorComplaint submission;

  @override
  Widget build(BuildContext context) {
    final createdAt = submission.createdAt;
    final locale = Localizations.localeOf(context).toString();
    final adminNote = submission.adminNote;

    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.submissionDetailsTitle,
      ),
      backgroundColor: AppColors.white,
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          CommonText(
            context.translate.submissionDetailsSectionTitle,
            fontSize: 16,
            weight: FontWeight.w600,
            color: AppColors.baseBlack,
          ),
          const Gap(12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.neutral300),
            ),
            child: Column(
              children: [
                _DetailRow(
                  iconAsset: AppSvgIcons.submissionCalendarIcon,
                  label: context.translate.submissionReferenceLabel,
                  value: _DetailValue(submission.reference),
                ),
                const _DetailDivider(),
                _DetailRow(
                  iconAsset: AppSvgIcons.submissionCalendarIcon,
                  label: context.translate.submissionStatusLabel,
                  value: SubmissionStatusBadge(status: submission.status),
                ),
                const _DetailDivider(),
                _DetailRow(
                  iconAsset: AppSvgIcons.submissionTimerIcon,
                  label: context.translate.submissionTypeLabel,
                  value: _DetailValue(submission.type.label(context)),
                ),
                if (createdAt != null) ...[
                  const _DetailDivider(),
                  _DetailRow(
                    iconAsset: AppSvgIcons.submissionCalendarIcon,
                    label: context.translate.submissionDateLabel,
                    value: _DetailValue(
                      DateFormat('yyyy / M / d', locale).format(createdAt),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Gap(12),
          CommonText(
            context.translate.submissionMessageLabel,
            fontSize: 16,
            weight: FontWeight.w500,
            color: AppColors.neutral1200,
          ),
          const Gap(8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.neutral1000),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  AppSvgIcons.submissionMessageIcon,
                  width: 18,
                  height: 18,
                ),
                const Gap(8),
                Expanded(
                  child: CommonText(
                    submission.message,
                    fontSize: 14,
                    weight: FontWeight.w400,
                    color: AppColors.neutral1200,
                  ),
                ),
              ],
            ),
          ),
          const Gap(12),
          CommonText(
            context.translate.submissionReplyLabel,
            fontSize: 16,
            weight: FontWeight.w500,
            color: AppColors.neutral1200,
          ),
          const Gap(8),
          if (adminNote != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryAlpha10,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.primary500Main),
              ),
              child: CommonText(
                adminNote,
                fontSize: 14,
                weight: FontWeight.w400,
                color: AppColors.primary500Main,
              ),
            )
          else
            CommonText(
              context.translate.submissionNoReplyYet,
              fontSize: 14,
              weight: FontWeight.w400,
              color: AppColors.neutral700,
            ),
        ],
      ),
    );
  }
}

/// One label/value pair in the details card, behind a tinted icon tile.
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.iconAsset,
    required this.label,
    required this.value,
  });

  final String iconAsset;
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryAlpha10,
              borderRadius: BorderRadius.circular(4),
            ),
            child: SvgPicture.asset(iconAsset, width: 20, height: 20),
          ),
          const Gap(8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(
                  label,
                  fontSize: 16,
                  weight: FontWeight.w700,
                  color: AppColors.neutral1200,
                ),
                const Gap(2),
                value,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailValue extends StatelessWidget {
  const _DetailValue(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return CommonText(
      text,
      fontSize: 14,
      weight: FontWeight.w400,
      // The design's neutral400 is ~1.9:1 against white — well under WCAG AA's
      // 4.5:1 minimum for text this size.
      color: AppColors.neutral700,
    );
  }
}

class _DetailDivider extends StatelessWidget {
  const _DetailDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: AppColors.neutral200);
  }
}
