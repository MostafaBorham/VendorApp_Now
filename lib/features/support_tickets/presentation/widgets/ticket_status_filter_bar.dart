import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_tickets_stats.dart';
import 'ticket_status_chip.dart';

class TicketStatusFilterBar extends StatelessWidget {
  const TicketStatusFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
    this.stats,
  });

  final SupportTicketStatus? selected;
  final ValueChanged<SupportTicketStatus?> onSelected;
  final SupportTicketsStats? stats;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterPill(
            label: context.translate.ticketStatusFilterAll,
            count: stats?.total,
            color: AppColors.neutral600,
            isSelected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final status in SupportTicketStatus.values) ...[
            const Gap(8),
            _StatusFilterPill(
              status: status,
              count: stats?.forStatus(status),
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
    this.count,
  });

  final SupportTicketStatus status;
  final bool isSelected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final (label, color) = ticketStatusPresentation(context, status);
    return _FilterPill(
      label: label,
      count: count,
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
    this.count,
  });

  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: FilterChip(
        showCheckmark: false,
        labelPadding: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: BorderSide(color: color.withValues(alpha: isSelected ? 1 : 0.3)),
        backgroundColor: color.withValues(alpha: 0.1),
        selectedColor: color,
        selected: isSelected,
        onSelected: (_) => onTap(),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        label: CommonText(
          count == null ? label : '$label ($count)',
          fontSize: 12,
          weight: FontWeight.w700,
          color: isSelected ? AppColors.white : color,
        ),
      ),
    );
  }
}
