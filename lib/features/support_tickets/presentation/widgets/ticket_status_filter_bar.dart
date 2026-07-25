import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../domain/models/support_ticket.dart';
import 'ticket_status_chip.dart';

/// Horizontally scrollable row of status filter pills — "All" plus one per
/// [SupportTicketStatus] — reusing [ticketStatusPresentation] so the colors
/// match the read-only [TicketStatusChip] shown elsewhere.
class TicketStatusFilterBar extends StatelessWidget {
  const TicketStatusFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// Null means "every status" (the "All" pill).
  final SupportTicketStatus? selected;
  final ValueChanged<SupportTicketStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterPill(
            label: context.translate.ticketStatusFilterAll,
            color: AppColors.neutral600,
            isSelected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final status in SupportTicketStatus.values) ...[
            const Gap(8),
            _StatusFilterPill(
              status: status,
              isSelected: selected == status,
              onTap: () => onSelected(status),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusFilterPill extends StatelessWidget {
  const _StatusFilterPill({
    required this.status,
    required this.isSelected,
    required this.onTap,
  });

  final SupportTicketStatus status;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (label, color) = ticketStatusPresentation(context, status);
    return _FilterPill(
      label: label,
      color: color,
      isSelected: isSelected,
      onTap: onTap,
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: isSelected ? 1 : 0.3)),
        ),
        child: CommonText(
          label,
          fontSize: 12,
          weight: FontWeight.w700,
          color: isSelected ? AppColors.white : color,
        ),
      ),
    );
  }
}
