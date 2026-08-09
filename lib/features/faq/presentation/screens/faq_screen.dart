import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import 'package:nowdelivery_vendor_app/features/application_information/presentation/controllers/application_information_provider.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/exceptions/application_information_exception.dart';
import '../../../support_tickets/presentation/screens/support_tickets_screen.dart';
import '../controllers/faq_search_controller.dart';
import '../widgets/faq_results_list.dart';
import '../widgets/faq_search_field.dart';

class FaqScreen extends ConsumerStatefulWidget {
  const FaqScreen({super.key});

  @override
  ConsumerState<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends ConsumerState<FaqScreen> {
  final FaqSearchController _searchController = FaqSearchController();

  int? _expandedIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contentAsync = ref.watch(applicationInformationProvider);

    return Scaffold(
      appBar: CommonAppBarWithBackButton(title: context.translate.faqTitle),
      backgroundColor: AppColors.neutral100,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: FaqSearchField(
              controller: _searchController.queryController.textController,
              onChanged: _searchController.queryController.onTextChanged,
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<String>(
              valueListenable: _searchController.queryController.queryNotifier,
              builder: (context, query, _) {
                return contentAsync.when(
                  loading: () => const AsyncContentLoading(),
                  error: (error, _) {
                    return AsyncContentMessageState(
                      title: context.translate.faqLoadErrorTitle,
                      message: isApplicationInformationServerFailure(error)
                          ? context.translate.faqServerErrorMessage
                          : context.translate.faqLoadErrorMessage,
                      onRetry: () => ref.invalidate(applicationInformationProvider),
                    );
                  },
                  data: (content) {
                    if (content.faqs.isEmpty) {
                      return AsyncContentMessageState(
                        title: context.translate.faqEmptyTitle,
                        message: context.translate.faqEmptyMessage,
                        onRetry: () => ref.invalidate(applicationInformationProvider),
                      );
                    }

                    final locale = Localizations.localeOf(context);
                    final items = _searchController.itemsFor(
                      content.faqs,
                      locale,
                    );
                    final visible = _searchController.visibleItems(
                      items,
                      query,
                    );

                    return RefreshIndicator(
                      color: AppColors.primary500Main,
                      onRefresh: () => refreshApplicationInformation(ref),
                      child: FaqResultsList(
                        items: visible,
                        expandedIndex: _expandedIndex,
                        onToggle: (sourceIndex) {
                          setState(() {
                            _expandedIndex = _expandedIndex == sourceIndex
                                ? null
                                : sourceIndex;
                          });
                        },
                        onContactSupport: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SupportTicketsScreen(),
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
