import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../../../legal_document/domain/exceptions/legal_content_exception.dart';
import '../../../support_tickets/presentation/pages/support_tickets_screen.dart';
import '../../domain/utils/faq_text.dart';
import '../../../legal_document/presentation/providers/legal_content_provider.dart';

/// Frequently Asked Questions screen: a searchable accordion of questions over
/// the branded green header, fetched live from the backend's Application
/// Information module (the same fetch/cache [legalContentProvider] already
/// does for Privacy Policy/Terms & Conditions — this just also reads the
/// `faqs` array from that same response).
class FaqScreen extends ConsumerStatefulWidget {
  const FaqScreen({super.key});

  @override
  ConsumerState<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends ConsumerState<FaqScreen> {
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

  @override
  Widget build(BuildContext context) {
    final contentAsync = ref.watch(legalContentProvider);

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
            child: contentAsync.when(
              loading: () => const AsyncContentLoading(),
              error: (error, _) {
                return AsyncContentMessageState(
                  title: context.translate.faqLoadErrorTitle,
                  message: isLegalContentServerFailure(error)
                      ? context.translate.faqServerErrorMessage
                      : context.translate.faqLoadErrorMessage,
                  onRetry: () => ref.invalidate(legalContentProvider),
                );
              },
              data: (content) {
                if (content.faqs.isEmpty) {
                  return AsyncContentMessageState(
                    title: context.translate.faqEmptyTitle,
                    message: context.translate.faqEmptyMessage,
                    onRetry: () => ref.invalidate(legalContentProvider),
                  );
                }

                final locale = Localizations.localeOf(context);
                final items = content.faqs
                    .map(
                      (faq) => (
                        id: faq.id,
                        question: faq.question.forLocale(locale),
                        answer: faqAnswerToPlainText(
                          faq.answer.forLocale(locale),
                        ),
                      ),
                    )
                    .toList();

                final query = _query.trim().toLowerCase();
                final visible =
                    <(int, ({int id, String question, String answer}))>[];
                for (var i = 0; i < items.length; i++) {
                  final item = items[i];
                  if (query.isEmpty ||
                      item.question.toLowerCase().contains(query) ||
                      item.answer.toLowerCase().contains(query)) {
                    visible.add((i, item));
                  }
                }

                return RefreshIndicator(
                  color: AppColors.primary500Main,
                  onRefresh: () => refreshLegalContent(ref),
                  child: visible.isEmpty
                      ? LayoutBuilder(
                          builder: (context, constraints) => SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight,
                              ),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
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
                                        onPressed: () =>
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const SupportTicketsScreen(),
                                              ),
                                            ),
                                        child: CommonText(
                                          context
                                              .translate
                                              .faqContactSupportCta,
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
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                          itemCount: visible.length,
                          separatorBuilder: (_, _) => const Gap(16),
                          itemBuilder: (context, i) {
                            final (index, item) = visible[i];
                            return _FaqItemCard(
                              key: ValueKey(item.id),
                              question: item.question,
                              answer: item.answer,
                              isExpanded: _expandedIndex == index,
                              onTap: () => setState(
                                () => _expandedIndex = _expandedIndex == index
                                    ? null
                                    : index,
                              ),
                            );
                          },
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
