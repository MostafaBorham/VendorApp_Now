import 'dart:async';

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

class FaqScreen extends ConsumerStatefulWidget {
  const FaqScreen({super.key});

  @override
  ConsumerState<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends ConsumerState<FaqScreen> {
  static const Duration _searchDebounce = Duration(milliseconds: 300);

  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _queryNotifier = ValueNotifier('');
  Timer? _searchDebounceTimer;
  Object? _cachedFaqSource;
  String? _cachedLocaleKey;
  List<_FaqSearchItem> _cachedFaqItems = const [];

  int? _expandedIndex = 0;

  void _onSearchChanged(String value) {
    _searchDebounceTimer?.cancel();

    if (value.isEmpty) {
      _queryNotifier.value = '';
      return;
    }

    _searchDebounceTimer = Timer(_searchDebounce, () {
      if (mounted) {
        _queryNotifier.value = value;
      }
    });
  }

  List<_FaqSearchItem> _faqItemsFor(List<dynamic> faqs, Locale locale) {
    final localeKey = locale.toLanguageTag();
    if (identical(_cachedFaqSource, faqs) && _cachedLocaleKey == localeKey) {
      return _cachedFaqItems;
    }

    _cachedFaqSource = faqs;
    _cachedLocaleKey = localeKey;
    _cachedFaqItems = List<_FaqSearchItem>.generate(faqs.length, (index) {
      final faq = faqs[index];
      final question = faq.question.forLocale(locale);
      final answer = faqAnswerToPlainText(faq.answer.forLocale(locale));
      return _FaqSearchItem(
        id: faq.id as int,
        sourceIndex: index,
        question: question,
        answer: answer,
        normalizedQuestion: question.toLowerCase(),
        normalizedAnswer: answer.toLowerCase(),
      );
    }, growable: false);
    return _cachedFaqItems;
  }

  List<_FaqSearchItem> _visibleFaqItems(
    List<_FaqSearchItem> items,
    String query,
  ) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return items;
    }

    return items
        .where(
          (item) =>
              item.normalizedQuestion.contains(normalizedQuery) ||
              item.normalizedAnswer.contains(normalizedQuery),
        )
        .toList(growable: false);
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _searchController.dispose();
    _queryNotifier.dispose();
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
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<String>(
              valueListenable: _queryNotifier,
              builder: (context, query, _) {
                return contentAsync.when(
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
                    final items = _faqItemsFor(content.faqs, locale);
                    final visible = _visibleFaqItems(items, query);

                    return RefreshIndicator(
                      color: AppColors.primary500Main,
                      onRefresh: () => refreshLegalContent(ref),
                      child: visible.isEmpty
                          ? LayoutBuilder(
                              builder: (context, constraints) =>
                                  SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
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
                                                context
                                                    .translate
                                                    .faqNoResultsMessage,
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
                                                  color:
                                                      AppColors.primary500Main,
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
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                16,
                                18,
                                16,
                              ),
                              itemCount: visible.length,
                              separatorBuilder: (_, _) => const Gap(16),
                              itemBuilder: (context, i) {
                                final item = visible[i];
                                return _FaqItemCard(
                                  key: ValueKey(item.id),
                                  question: item.question,
                                  answer: item.answer,
                                  isExpanded:
                                      _expandedIndex == item.sourceIndex,
                                  onTap: () => setState(
                                    () => _expandedIndex =
                                        _expandedIndex == item.sourceIndex
                                        ? null
                                        : item.sourceIndex,
                                  ),
                                );
                              },
                            ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqSearchItem {
  const _FaqSearchItem({
    required this.id,
    required this.sourceIndex,
    required this.question,
    required this.answer,
    required this.normalizedQuestion,
    required this.normalizedAnswer,
  });

  final int id;
  final int sourceIndex;
  final String question;
  final String answer;
  final String normalizedQuestion;
  final String normalizedAnswer;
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
