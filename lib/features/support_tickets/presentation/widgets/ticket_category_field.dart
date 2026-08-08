import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../../domain/entities/support_ticket_category.dart';

/// The "category" row on the new-ticket form: a field-shaped button that opens
/// a sheet of the five categories the backend accepts.
class TicketCategoryField extends StatelessWidget {
  const TicketCategoryField({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final SupportTicketCategory? selected;
  final ValueChanged<SupportTicketCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final category = selected;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            context.translate.ticketCategoryLabel,
            fontSize: 16,
            weight: FontWeight.w500,
            color: AppColors.neutral1200,
          ),
          const Gap(8),
          Semantics(
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () async {
                final picked = await _showCategorySheet(context, category);
                if (picked != null) onSelected(picked);
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: category == null
                        ? AppColors.neutral400
                        : AppColors.neutral1000,
                  ),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      AppSvgIcons.ticketCategoryFieldIcon,
                      width: 18,
                      height: 18,
                    ),
                    const Gap(8),
                    Expanded(
                      child: CommonText(
                        category == null
                            ? context.translate.ticketCategoryHint
                            : ticketCategoryLabel(context, category),
                        fontSize: 14,
                        weight: FontWeight.w400,
                        // The design's neutral300 placeholder is ~1.6:1 on
                        // white — too faint to read.
                        color: category == null
                            ? AppColors.neutral400
                            : AppColors.neutral1200,
                        maxlines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Gap(8),
                    SvgPicture.asset(
                      AppSvgIcons.arrowDownIcon,
                      width: 20,
                      height: 20,
                      // The shared asset is the green FAQ chevron; this field
                      // wants the design's muted grey one.
                      colorFilter: const ColorFilter.mode(
                        AppColors.neutral600,
                        BlendMode.srcIn,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<SupportTicketCategory?> _showCategorySheet(
  BuildContext context,
  SupportTicketCategory? selected,
) {
  return showModalBottomSheet<SupportTicketCategory>(
    context: context,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Gap(8),
          for (final category in SupportTicketCategory.values)
            ListTile(
              title: CommonText(
                ticketCategoryLabel(context, category),
                fontSize: 14,
                weight: FontWeight.w500,
                color: AppColors.neutral1200,
              ),
              trailing: category == selected
                  ? const Icon(
                      Icons.check,
                      size: 20,
                      color: AppColors.primary500Main,
                    )
                  : null,
              onTap: () => Navigator.of(sheetContext).pop(category),
            ),
          const Gap(8),
        ],
      ),
    ),
  );
}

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
