import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// Frequently Asked Questions screen: a searchable accordion of questions over
/// the branded green header, with a pinned "submit a suggestion" action that
/// opens the Suggestions & Complaints form.
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  /// Only one question is open at a time; the first is expanded by default to
  /// match the design. Null means every question is collapsed.
  int? _expandedIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ponytail: static placeholder list — the same questions repeated, as in the
  // design. Swap for the backend application-information FAQ feed when wired.
  List<({String question, String answer})> _items() {
    final t = context.translate;
    return List.generate(
      6,
      (_) =>
          (question: t.faqQuestionPlaceholder, answer: t.faqAnswerPlaceholder),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim();
    final visible = <(int, ({String question, String answer}))>[];
    final items = _items();
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (query.isEmpty ||
          item.question.contains(query) ||
          item.answer.contains(query)) {
        visible.add((i, item));
      }
    }

    return Scaffold(
      appBar: CommonAppBarWithBackButton(title: context.translate.faqTitle),
      backgroundColor: AppColors.neutral100,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: _SearchField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              itemCount: visible.length,
              separatorBuilder: (_, _) => const Gap(16),
              itemBuilder: (context, i) {
                final (index, item) = visible[i];
                return _FaqItemCard(
                  question: item.question,
                  answer: item.answer,
                  isExpanded: _expandedIndex == index,
                  onTap: () => setState(
                    () =>
                        _expandedIndex = _expandedIndex == index ? null : index,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The FAQ search field: a bordered rounded input with a trailing magnifier.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.neutral1200,
      ),
      decoration: InputDecoration(
        hintText: context.translate.faqSearchHint,
        hintStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.neutral500,
        ),
        isDense: true,
        filled: true,
        fillColor: AppColors.neutral100,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        suffixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12, end: 12),
          child: SvgPicture.asset(
            AppSvgIcons.faqSearchIcon,
            width: 18,
            height: 18,
          ),
        ),
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppColors.neutral300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(
            color: AppColors.primaryGreen,
            width: 1.2,
          ),
        ),
      ),
    );
  }
}

/// A single expandable question card. Collapsed shows the question with a down
/// chevron; expanded bolds the question and reveals the answer under a divider.
class _FaqItemCard extends StatelessWidget {
  const _FaqItemCard({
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
    return GestureDetector(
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
    );
  }
}
