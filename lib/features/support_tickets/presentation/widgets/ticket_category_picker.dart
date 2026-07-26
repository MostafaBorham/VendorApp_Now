import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../domain/models/support_ticket_category.dart';

/// Lets the vendor classify a brand-new ticket before sending its first
/// message — the backend uses `category` to route/filter tickets
/// (`StoreVendorSupportTicketRequest` accepts exactly these 5 values), but
/// nothing in the composer surfaced it before, so every ticket silently
/// defaulted to "other".
class TicketCategoryPicker extends StatelessWidget {
  const TicketCategoryPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final SupportTicketCategory selected;
  final ValueChanged<SupportTicketCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        CommonText(
          context.translate.ticketCategoryLabel,
          fontSize: 12,
          weight: FontWeight.w600,
          color: AppColors.neutral500,
        ),
        const Gap(6),
        SizedBox(
          height: 32,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final category in SupportTicketCategory.values) ...[
                _CategoryPill(
                  category: category,
                  isSelected: category == selected,
                  onTap: () => onSelected(category),
                ),
                if (category != SupportTicketCategory.values.last) const Gap(8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final SupportTicketCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = ticketCategoryLabel(context, category);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary500Main : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary500Main : AppColors.neutral200,
          ),
        ),
        child: CommonText(
          label,
          fontSize: 12,
          weight: FontWeight.w600,
          color: isSelected ? AppColors.white : AppColors.neutral600,
        ),
      ),
    );
  }
}

/// The localized label for a ticket category — shared by [TicketCategoryPicker]
/// and anywhere else a ticket's category is displayed (the list, the chat
/// screen's status bar), so all three agree on the same wording.
String ticketCategoryLabel(
  BuildContext context,
  SupportTicketCategory category,
) {
  return switch (category) {
    SupportTicketCategory.technical =>
      context.translate.ticketCategoryTechnical,
    SupportTicketCategory.financial =>
      context.translate.ticketCategoryFinancial,
    SupportTicketCategory.ordersAndBanners =>
      context.translate.ticketCategoryOrdersAndBanners,
    SupportTicketCategory.branchesInventory =>
      context.translate.ticketCategoryBranchesInventory,
    SupportTicketCategory.other => context.translate.ticketCategoryOther,
  };
}
