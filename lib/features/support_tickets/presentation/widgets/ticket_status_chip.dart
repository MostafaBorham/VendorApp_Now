import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../domain/entities/support_ticket.dart';

/// A small colored pill showing a ticket's workflow status, shared between
/// the ticket list and the conversation screen so both agree on the same
/// labels/colors.
class TicketStatusChip extends StatelessWidget {
  const TicketStatusChip({
    super.key,
    required this.status,
    this.onHeader = false,
  });

  final SupportTicketStatus status;

  /// On the green header the badge drops its status colour for the design's
  /// translucent-white treatment — the status accents have no contrast there.
  final bool onHeader;

  @override
  Widget build(BuildContext context) {
    final palette = onHeader
        ? (
            accent: AppColors.neutral100,
            surface: AppColors.neutral100.withValues(alpha: 0.2),
          )
        : ticketStatusPalette(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(1000),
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
          const Gap(4),
          CommonText(
            ticketStatusLabel(context, status),
            fontSize: 12,
            weight: FontWeight.w500,
            color: palette.accent,
          ),
        ],
      ),
    );
  }
}

/// The colours a ticket status is drawn with: [accent] tints the label and the
/// dot, [surface] fills the pill behind them. Mirrors the submissions
/// feature's `submissionStatusPalette` so both features' badges read alike.
({Color accent, Color surface}) ticketStatusPalette(
  SupportTicketStatus status,
) => switch (status) {
  // The design fills the pending badge with #FFD008 and writes the label in
  // that same yellow — ~1.5:1 on white. The label takes the app's darker
  // mustard instead so it stays readable.
  SupportTicketStatus.pending => (
    accent: AppColors.yellow500,
    surface: AppColors.yellowAlpha10,
  ),
  SupportTicketStatus.processing => (
    accent: AppColors.blue500,
    surface: AppColors.blueAlpha15,
  ),
  SupportTicketStatus.underReview => (
    accent: AppColors.color_1ED29C,
    surface: AppColors.greenAlpha10,
  ),
  SupportTicketStatus.closed => (
    accent: AppColors.neutral1200,
    surface: AppColors.neutralAlpha10,
  ),
};

/// The localized label for a ticket status — shared by [TicketStatusChip] and
/// the list's status filter bar so both agree.
String ticketStatusLabel(BuildContext context, SupportTicketStatus status) {
  return switch (status) {
    SupportTicketStatus.pending => context.translate.ticketStatusPending,
    SupportTicketStatus.processing => context.translate.ticketStatusProcessing,
    SupportTicketStatus.underReview =>
      context.translate.ticketStatusUnderReview,
    SupportTicketStatus.closed => context.translate.ticketStatusClosed,
  };
}
