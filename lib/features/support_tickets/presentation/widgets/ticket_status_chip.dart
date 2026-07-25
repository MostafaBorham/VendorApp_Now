import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../domain/models/support_ticket.dart';

/// A small colored pill showing a ticket's workflow status, shared between
/// the ticket list and the conversation screen so both agree on the same
/// labels/colors.
class TicketStatusChip extends StatelessWidget {
  const TicketStatusChip({super.key, required this.status});

  final SupportTicketStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = ticketStatusPresentation(context, status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: CommonText(
        label,
        fontSize: 10,
        weight: FontWeight.w700,
        color: color,
      ),
    );
  }
}

/// The localized label and accent color for a ticket status — shared by
/// [TicketStatusChip] and the list's status filter bar so both agree.
(String, Color) ticketStatusPresentation(
  BuildContext context,
  SupportTicketStatus status,
) {
  return switch (status) {
    SupportTicketStatus.pending => (
      context.translate.ticketStatusPending,
      AppColors.warning,
    ),
    SupportTicketStatus.processing => (
      context.translate.ticketStatusProcessing,
      AppColors.primary500Main,
    ),
    SupportTicketStatus.underReview => (
      context.translate.ticketStatusUnderReview,
      AppColors.color_1ED29C,
    ),
    SupportTicketStatus.closed => (
      context.translate.ticketStatusClosed,
      AppColors.neutral500,
    ),
  };
}
