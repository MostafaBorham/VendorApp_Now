import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/faq/presentation/viewmodels/faq_search_controller.dart';
import 'package:svg_flutter/svg.dart';

class FaqResultsList extends StatelessWidget {
  const FaqResultsList({
    super.key,
    required this.items,
    required this.expandedIndex,
    required this.onToggle,
    required this.onContactSupport,
  });

  final List<FaqSearchItem> items;
  final int? expandedIndex;
  final ValueChanged<int> onToggle;
  final VoidCallback onContactSupport;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _FaqNoResultsState(onContactSupport: onContactSupport);
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const Gap(16),
      itemBuilder: (context, index) {
        final item = items[index];
        return _FaqItemCard(
          key: ValueKey(item.id),
          question: item.question,
          answer: item.answer,
          isExpanded: expandedIndex == item.sourceIndex,
          onTap: () => onToggle(item.sourceIndex),
        );
      },
    );
  }
}

class _FaqNoResultsState extends StatelessWidget {
  const _FaqNoResultsState({required this.onContactSupport});

  final VoidCallback onContactSupport;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CommonText(
                      context.translate.faqNoResultsMessage,
                      fontSize: 15,
                      weight: FontWeight.w500,
                      color: AppColors.neutral600,
                      alignment: TextAlign.center,
                    ),
                    const Gap(12),
                    TextButton(
                      onPressed: onContactSupport,
                      child: CommonText(
                        context.translate.faqContactSupportCta,
                        fontSize: 16,
                        weight: FontWeight.w600,
                        color: AppColors.primary500Main,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FaqItemCard extends StatelessWidget {
  const _FaqItemCard({
    super.key,
    required this.question,
    required this.answer,
    required this.isExpanded,
    required this.onTap,
  });

  final String question;
  final String answer;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: question,
      expanded: isExpanded,
      value: isExpanded ? answer : null,
      onTap: onTap,
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.neutral200),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CommonText(
                      question,
                      fontSize: 16,
                      weight: isExpanded ? FontWeight.w700 : FontWeight.w500,
                      color: AppColors.neutral1200,
                      alignment: TextAlign.start,
                    ),
                  ),
                  const Gap(12),
                  SvgPicture.asset(
                    isExpanded
                        ? AppSvgIcons.arrowUpIcon
                        : AppSvgIcons.arrowDownIcon,
                    width: 24,
                    height: 24,
                  ),
                ],
              ),
              if (isExpanded) ...[
                const Gap(12),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.neutral200,
                ),
                const Gap(12),
                CommonText(
                  answer,
                  fontSize: 14,
                  weight: FontWeight.w500,
                  color: AppColors.neutral600,
                  alignment: TextAlign.start,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
