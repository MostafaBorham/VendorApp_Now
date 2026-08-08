import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../../domain/entities/pending_attachment.dart';
import 'pending_attachment_preview.dart';

/// The "attachments and proof" block on the new-ticket form: a tinted panel
/// holding a dashed dropzone, the supported-formats note, and thumbnails of
/// whatever has been picked so far.
class TicketAttachmentsField extends StatelessWidget {
  const TicketAttachmentsField({
    super.key,
    required this.attachments,
    required this.isPicking,
    required this.onPick,
    required this.onRemoveAt,
  });

  final List<PendingAttachment> attachments;
  final bool isPicking;
  final VoidCallback onPick;
  final ValueChanged<int> onRemoveAt;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          context.translate.ticketAttachmentsLabel,
          fontSize: 16,
          weight: FontWeight.w500,
          color: AppColors.neutral1200,
        ),
        const Gap(12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [
                AppColors.secondaryLime.withValues(alpha: 0.05),
                AppColors.primary500Main.withValues(alpha: 0.05),
              ],
            ),
          ),
          child: Column(
            children: [
              Semantics(
                button: true,
                enabled: !isPicking,
                child: InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: isPicking ? null : onPick,
                  child: CustomPaint(
                    painter: const _DashedBorderPainter(),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.neutral100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Column(
                        children: [
                          if (isPicking)
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primary500Main,
                                ),
                              ),
                            )
                          else
                            SvgPicture.asset(
                              AppSvgIcons.ticketUploadIcon,
                              width: 20,
                              height: 20,
                            ),
                          const Gap(10),
                          CommonText(
                            context.translate.ticketAttachmentsUploadCta,
                            fontSize: 14,
                            weight: FontWeight.w500,
                            color: AppColors.primary500Main,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Gap(12),
              CommonText(
                context.translate.ticketAttachmentsFormatsNote,
                fontSize: 12,
                weight: FontWeight.w400,
                color: AppColors.neutral600,
                alignment: TextAlign.center,
              ),
              if (attachments.isNotEmpty) ...[
                const Gap(12),
                PendingAttachmentsPreview(
                  attachments: attachments,
                  onRemoveAt: onRemoveAt,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Dashed rounded outline around the dropzone. Flutter has no dashed
/// `BorderSide`, and one painter beats pulling in a package for it.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter();

  static const double _dash = 5;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.neutral600
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(4)),
      );

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + _dash),
          paint,
        );
        distance += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => false;
}
