import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../../domain/models/support_ticket.dart';
import 'ticket_category_picker.dart' show ticketCategoryLabel;
import 'ticket_status_chip.dart';

/// A tappable Support Tickets row: avatar placeholder, ticket number, status,
/// message preview and an optional unread-count badge.
class SupportTicketCard extends StatelessWidget {
  const SupportTicketCard({
    super.key,
    required this.ticket,
    required this.onTap,
  });

  final SupportTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _TicketAvatar(),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: CommonText(
                          context.translate.ticketNumber(ticket.number),
                          fontSize: 16,
                          weight: FontWeight.w700,
                          color: AppColors.neutral1200,
                          maxlines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(8),
                      TicketStatusChip(status: ticket.status),
                    ],
                  ),
                  const Gap(4),
                  CommonText(
                    ticketCategoryLabel(context, ticket.category),
                    fontSize: 11,
                    weight: FontWeight.w600,
                    color: AppColors.neutral500,
                  ),
                  const Gap(6),
                  CommonText(
                    ticket.preview,
                    fontSize: 12,
                    weight: FontWeight.w400,
                    color: AppColors.neutral400,
                    maxlines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (ticket.unreadCount > 0) ...[
              const Gap(10),
              _UnreadBadge(count: ticket.unreadCount),
            ],
          ],
        ),
      ),
    );
  }
}

/// Pale circular avatar placeholder — not redesigned.
class _TicketAvatar extends StatelessWidget {
  const _TicketAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.neutral200,
        shape: BoxShape.circle,
      ),
      child: SvgPicture.asset(
        AppSvgIcons.personIcon,
        width: 22,
        height: 22,
        colorFilter: const ColorFilter.mode(
          AppColors.neutral500,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

/// Green circular badge showing the number of unread replies.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary500Main,
        shape: BoxShape.circle,
      ),
      child: CommonText(
        '$count',
        fontSize: 12,
        weight: FontWeight.w700,
        color: AppColors.white,
      ),
    );
  }
}
