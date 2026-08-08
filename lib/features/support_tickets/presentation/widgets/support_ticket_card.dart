import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../../domain/entities/support_ticket.dart';
import 'ticket_status_chip.dart';

/// A tappable Support Tickets row: avatar on the start edge, ticket number and
/// status on the first line, and the message preview underneath — prefixed by
/// an unread-count badge whenever there are replies the vendor hasn't seen.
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
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _TicketAvatar(),
            const Gap(8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CommonText(
                          context.translate.ticketNumber(ticket.number),
                          fontSize: 16,
                          weight: FontWeight.w700,
                          color: AppColors.neutral1200,
                          maxlines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(4),
                      TicketStatusChip(status: ticket.status),
                    ],
                  ),
                  const Gap(8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CommonText(
                          ticket.preview,
                          fontSize: 12,
                          weight: FontWeight.w400,
                          color: AppColors.neutral600,
                          maxlines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (ticket.unreadCount > 0) ...[
                        const Gap(4),
                        _UnreadBadge(count: ticket.unreadCount),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pale green circle with the design's user glyph.
class _TicketAvatar extends StatelessWidget {
  const _TicketAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primaryAlpha10,
        shape: BoxShape.circle,
      ),
      child: SvgPicture.asset(AppSvgIcons.personIcon, width: 24, height: 24),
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
      width: 25,
      height: 25,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary500Main,
        shape: BoxShape.circle,
      ),
      child: CommonText(
        '$count',
        fontSize: 12,
        weight: FontWeight.w700,
        color: AppColors.neutral100,
      ),
    );
  }
}
