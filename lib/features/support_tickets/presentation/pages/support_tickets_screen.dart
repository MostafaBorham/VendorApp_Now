import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:svg_flutter/svg.dart';

import '../../domain/models/support_ticket.dart';
import '../providers/support_tickets_provider.dart';
import '../widgets/support_ticket_card.dart';
import '../widgets/ticket_search_field.dart';
import '../widgets/ticket_status_filter_bar.dart';
import 'ticket_chat_screen.dart';

/// How close to the bottom (in pixels) the vendor must scroll before the
/// next page is requested — mirrors "My Submissions"'/"Orders Log"'s
/// identical threshold and reasoning elsewhere in the app.
const double _loadMoreThreshold = 300;

/// Lists the vendor's support tickets and offers a "Create New Ticket" action.
class SupportTicketsScreen extends ConsumerStatefulWidget {
  const SupportTicketsScreen({super.key});

  /// [ticket] is null for "Create New Ticket" — a brand-new conversation
  /// with no history yet, as opposed to reopening an existing one.
  Future<void> _openTicket(
    BuildContext context,
    WidgetRef ref,
    SupportTicket? ticket,
  ) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TicketChatScreen(ticket: ticket)));
    ref.invalidate(supportTicketsProvider);
  }

  @override
  ConsumerState<SupportTicketsScreen> createState() =>
      _SupportTicketsScreenState();
}

class _SupportTicketsScreenState extends ConsumerState<SupportTicketsScreen> {
  static const Duration _searchDebounce = Duration(milliseconds: 300);

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  /// Mirrors the filter just tapped so the bar highlights it instantly,
  /// rather than waiting on the async reload (which briefly has no value
  /// while its own [AsyncLoading] is in flight).
  SupportTicketStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    ref.listenManual(supportTicketsProvider, (previous, next) {
      if (next.hasError && previous?.hasError != true) {
        final message = context.translate.supportTicketsLoadFailed;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      ref.read(supportTicketsProvider.notifier).loadMore();
    }
  }

  /// Debounced so a fast typist doesn't re-query on every keystroke — only
  /// once typing pauses. Clearing the field applies immediately, since a
  /// deliberate clear should feel instant.
  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();

    if (value.isEmpty) {
      ref.read(supportTicketsProvider.notifier).updateSearch('');
      return;
    }

    _debounceTimer = Timer(_searchDebounce, () {
      if (mounted) {
        ref.read(supportTicketsProvider.notifier).updateSearch(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ticketsState = ref.watch(supportTicketsProvider);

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
              controller: _searchController,
              onChanged: _onSearchChanged,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: TicketStatusFilterBar(
              selected: _selectedStatus,
              onSelected: (status) {
                setState(() => _selectedStatus = status);
                ref.read(supportTicketsProvider.notifier).updateStatusFilter(status);
              },
            ),
          ),
          const Gap(8),
          Expanded(
            child: ticketsState.when(
              data: (state) => _buildList(context, state),
              loading: () => const _SupportTicketsSkeleton(),
              error: (error, stackTrace) => _SupportTicketsErrorState(
                onRetry: () => ref.invalidate(supportTicketsProvider),
              ),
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
            onPressed: () => widget._openTicket(context, ref, null),
          ),
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context, SupportTicketsState state) {
    if (state.tickets.isEmpty) {
      return _SupportTicketsEmptyState(
        hasActiveFilter: state.search.isNotEmpty || state.statusFilter != null,
        onRefresh: () => ref.read(supportTicketsProvider.notifier).refresh(),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary500Main,
      onRefresh: () => ref.read(supportTicketsProvider.notifier).refresh(),
      child: ListView.separated(
        controller: _scrollController,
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
            onTap: () => widget._openTicket(context, ref, ticket),
          );
        },
      ),
    );
  }
}

/// Shown when the vendor has no support tickets yet, once loading has
/// finished — a pull-to-refresh wraps it so the empty state can still be
/// re-checked without leaving the screen.
class _SupportTicketsEmptyState extends StatelessWidget {
  const _SupportTicketsEmptyState({
    required this.hasActiveFilter,
    required this.onRefresh,
  });

  /// True when a search term or status filter is currently applied — the
  /// vendor may well have tickets, just none matching, so the message
  /// shouldn't claim they've never opened one.
  final bool hasActiveFilter;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary500Main,
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(AppSvgIcons.notFoundIcon),
                    const Gap(16),
                    CommonText(
                      hasActiveFilter
                          ? context.translate.supportTicketsNoResults
                          : context.translate.supportTicketsEmpty,
                      fontSize: 16,
                      weight: FontWeight.w500,
                      color: AppColors.neutral500,
                      alignment: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared centred title/message/retry layout for the load-error state —
/// same shape as `_SubmissionsErrorState`/`OrderLoadErrorState` elsewhere.
class _SupportTicketsErrorState extends StatelessWidget {
  const _SupportTicketsErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CommonText(
              context.translate.supportTicketsLoadFailed,
              fontSize: 15,
              weight: FontWeight.w500,
              color: AppColors.neutral600,
              alignment: TextAlign.center,
            ),
            const Gap(12),
            TextButton(
              onPressed: onRetry,
              child: CommonText(
                context.translate.retryButtonLabel,
                fontSize: 16,
                weight: FontWeight.w600,
                color: AppColors.primary500Main,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown while the ticket list's first fetch is in flight — the real
/// [SupportTicketCard] filled with placeholder content and shaded by
/// [Skeletonizer], mirroring "My Submissions"'/"Orders Log"'s loading state.
class _SupportTicketsSkeleton extends StatelessWidget {
  const _SupportTicketsSkeleton();

  static const int _itemCount = 5;

  static const SupportTicket _placeholder = SupportTicket(
    id: 0,
    number: '00000',
    preview: 'Sample ticket preview text used only for the loading skeleton.',
  );

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: _itemCount,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
        itemBuilder: (_, _) => SupportTicketCard(
          ticket: _placeholder,
          onTap: () {},
        ),
      ),
    );
  }
}
