import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../domain/entities/support_ticket.dart';
import 'ticket_status_chip.dart';

/// The horizontal row of status filters above the ticket list: "All" first,
/// then one pill per status. The selected pill is filled green; the rest are
/// plain white outlines.
class TicketStatusFilterBar extends StatelessWidget {
  const TicketStatusFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final SupportTicketStatus? selected;
  final ValueChanged<SupportTicketStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 37,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterPill(
            label: context.translate.ticketStatusFilterAll,
            isSelected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final status in SupportTicketStatus.values) ...[
            const Gap(8),
            _FilterPill(
              label: ticketStatusLabel(context, status),
              isSelected: selected == status,
              onTap: () => onSelected(status),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 17),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary500Main : AppColors.white,
            borderRadius: BorderRadius.circular(100),
            border: isSelected
                ? null
                : Border.all(color: AppColors.neutral200),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary500Main.withValues(alpha: 0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: CommonText(
            label,
            fontSize: 14,
            weight: FontWeight.w500,
            color: isSelected ? AppColors.white : AppColors.neutral1200,
          ),
        ),
      ),
    );
  }
}
