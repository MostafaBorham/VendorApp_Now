import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../../domain/models/vendor_complaint.dart';
import '../../domain/constants/complaint_submission_type.dart';
import 'submission_status_badge.dart';

/// One row in the submissions list: the reference and status badge, a two-line
/// preview of the message, a footer with the date and type, and a stripe in the
/// status colour down the card's start edge.
class SubmissionCard extends StatelessWidget {
  const SubmissionCard({super.key, required this.submission, this.onTap});

  final VendorComplaint submission;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final createdAt = submission.createdAt;
    final locale = Localizations.localeOf(context).toString();
    final palette = submissionStatusPalette(submission.status);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.neutral200),
        ),
        child: Stack(
          children: [
            Padding(
              // 12 all round, plus the 6px the stripe takes off the start edge.
              padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CommonText(
                          submission.reference,
                          fontSize: 14,
                          weight: FontWeight.w600,
                          color: AppColors.neutral1200,
                          maxlines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(8),
                      SubmissionStatusBadge(status: submission.status),
                    ],
                  ),
                  const Gap(8),
                  CommonText(
                    submission.message,
                    fontSize: 12,
                    weight: FontWeight.w500,
                    color: AppColors.neutral1200,
                    maxlines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Gap(8),
                  Row(
                    children: [
                      if (createdAt != null) ...[
                        _CardMeta(
                          iconAsset: AppSvgIcons.submissionCalendarSmallIcon,
                          label: DateFormat(
                            'yyyy / M / d',
                            locale,
                          ).format(createdAt),
                        ),
                        const Gap(16),
                      ],
                      _CardMeta(
                        iconAsset: AppSvgIcons.submissionTypeIcon,
                        label: submission.type.label(context),
                      ),
                      const Spacer(),
                      // Points at the details screen: right in English, left
                      // in Arabic.
                      SvgPicture.asset(
                        AppSvgIcons.arrowRightIcon,
                        width: 16,
                        height: 16,
                        matchTextDirection: true,
                        colorFilter: const ColorFilter.mode(
                          AppColors.primary500Main,
                          BlendMode.srcIn,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 6, color: palette.accent),
            ),
          ],
        ),
      ),
    );
  }
}

/// An icon/label pair in the card footer.
class _CardMeta extends StatelessWidget {
  const _CardMeta({required this.iconAsset, required this.label});

  final String iconAsset;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          iconAsset,
          width: 14,
          height: 14,
          colorFilter: const ColorFilter.mode(
            AppColors.neutral700,
            BlendMode.srcIn,
          ),
        ),
        const Gap(6),
        CommonText(
          label,
          fontSize: 12,
          weight: FontWeight.w500,
          // The design's neutral600 is ~3.4:1 against white — under WCAG AA's
          // 4.5:1 minimum for text this size.
          color: AppColors.neutral700,
        ),
      ],
    );
  }
}
