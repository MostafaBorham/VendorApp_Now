import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/pagination_scroll_controller.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/action_toast.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

import '../coordinators/support_tickets_flow_coordinator.dart';
import '../coordinators/support_tickets_flow_providers.dart';
import '../providers/support_tickets_provider.dart';
import '../providers/ui/support_tickets_ui_providers.dart';
import '../widgets/support_ticket_card.dart';
import '../widgets/support_tickets_empty_state.dart';
import '../widgets/support_tickets_error_state.dart';
import '../widgets/support_tickets_skeleton.dart';
import '../widgets/ticket_search_field.dart';
import '../widgets/ticket_status_filter_bar.dart';

class SupportTicketsScreen extends ConsumerWidget {
  const SupportTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchController = ref.watch(supportTicketsSearchControllerProvider);
    final paginationController = ref.watch(
      supportTicketsPaginationControllerProvider,
    );
    final flowCoordinator = ref.read(supportTicketsFlowCoordinatorProvider);

    ref.listen(supportTicketsProvider, (previous, next) {
      if (next.hasError && previous?.hasError != true) {
        ActionToast.show(context, context.translate.supportTicketsLoadFailed);
      }
    });

    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.helpSupportTicketsTitle,
      ),
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
            child: TicketSearchField(
              controller: searchController.textController,
              onChanged: searchController.onTextChanged,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Consumer(
              builder: (context, ref, _) {
                final selectedStatus = ref.watch(
                  supportTicketsProvider.select(
                    (state) => state.asData?.value.statusFilter,
                  ),
                );
                final stats = ref.watch(
                  supportTicketsProvider.select((state) => state.value?.stats),
                );
                return TicketStatusFilterBar(
                  selected: selectedStatus,
                  stats: stats,
                  onSelected: (status) {
                    ref
                        .read(supportTicketsProvider.notifier)
                        .updateStatusFilter(status);
                  },
                );
              },
            ),
          ),
          const Gap(8),
          Expanded(
            child: Consumer(
              builder: (context, ref, _) {
                final ticketsState = ref.watch(supportTicketsProvider);
                return ticketsState.when(
                  data: (state) => _buildList(
                    context,
                    ref,
                    state,
                    paginationController,
                    flowCoordinator,
                  ),
                  loading: () => const SupportTicketsSkeleton(),
                  error: (error, stackTrace) => SupportTicketsErrorState(
                    onRetry: () {
                      searchController.reset();
                      ref.invalidate(supportTicketsProvider);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      persistentFooterButtons: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: PrimaryActionButton(
            label: context.translate.ticketCreateNew,
            isEnabled: true,
            height: 56,
            borderRadius: 12,
            fontWeight: FontWeight.w700,
            onPressed: () =>
                flowCoordinator.openTicketChat(context, ref, ticket: null),
          ),
        ),
      ],
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    SupportTicketsState state,
    PaginationScrollController paginationController,
    SupportTicketsFlowCoordinator flowCoordinator,
  ) {
    if (state.tickets.isEmpty) {
      return SupportTicketsEmptyState(
        hasActiveFilter: state.search.isNotEmpty || state.statusFilter != null,
        onRefresh: () => ref.read(supportTicketsProvider.notifier).refresh(),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary500Main,
      onRefresh: () => ref.read(supportTicketsProvider.notifier).refresh(),
      child: ListView.separated(
        controller: paginationController.scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: state.tickets.length + (state.isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) =>
            const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
        itemBuilder: (_, index) {
          if (index >= state.tickets.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
            );
          }

          final ticket = state.tickets[index];
          return SupportTicketCard(
            ticket: ticket,
            onTap: () =>
                flowCoordinator.openTicketChat(context, ref, ticket: ticket),
          );
        },
      ),
    );
  }
}
