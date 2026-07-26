import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';

import '../../application/support_tickets_providers.dart';
import '../../application/support_tickets_queries.dart';
import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_tickets_stats.dart';

export '../../application/support_tickets_providers.dart'
    show vendorSupportTicketsRepositoryProvider;

/// The ticket list plus whatever's needed to page through and filter it.
class SupportTicketsState {
  const SupportTicketsState({
    required this.tickets,
    required this.hasMore,
    required this.page,
    this.isLoadingMore = false,
    this.search = '',
    this.statusFilter,
    this.stats,
  });

  final List<SupportTicket> tickets;
  final bool hasMore;
  final int page;

  /// True while a background "load more" request is in flight — distinct
  /// from the initial load, which the surrounding [AsyncValue] already
  /// covers via its own loading state.
  final bool isLoadingMore;

  /// The search text currently applied — kept here (not just on the text
  /// field) so [loadMore]/[refresh] can repeat it on later pages.
  final String search;

  /// Null means "every status" — otherwise only tickets in this status are
  /// requested from the backend.
  final SupportTicketStatus? statusFilter;

  /// The last *unfiltered-by-status* stats snapshot — see
  /// [SupportTicketsStats]'s own doc comment for why a snapshot taken while
  /// a status filter is active can't be trusted for every status at once.
  final SupportTicketsStats? stats;

  SupportTicketsState copyWith({
    List<SupportTicket>? tickets,
    bool? hasMore,
    int? page,
    bool? isLoadingMore,
    String? search,
    SupportTicketStatus? statusFilter,
    SupportTicketsStats? stats,
  }) {
    return SupportTicketsState(
      tickets: tickets ?? this.tickets,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      search: search ?? this.search,
      statusFilter: statusFilter ?? this.statusFilter,
      stats: stats ?? this.stats,
    );
  }
}

/// Loads the vendor's support tickets a page at a time, optionally narrowed
/// by a search query and/or status. The initial page loads via [build];
/// [loadMore] appends subsequent pages as the list is scrolled, using the
/// backend's `meta.current_page`/`meta.last_page` to know when it has
/// reached the end. [updateSearch]/[updateStatusFilter] restart from page 1
/// with the new filters, since a filtered result set invalidates whatever
/// was already loaded.
class SupportTicketsNotifier extends AsyncNotifier<SupportTicketsState> {
  static const int perPage = 20;

  @override
  Future<SupportTicketsState> build() {
    return _loadFirstPage(search: '', statusFilter: null, previousStats: null);
  }

  Future<SupportTicketsState> _loadFirstPage({
    required String search,
    required SupportTicketStatus? statusFilter,
    required SupportTicketsStats? previousStats,
  }) async {
    final result = await ref
        .read(listSupportTicketsUseCaseProvider)
        .call(
          ListSupportTicketsQuery(
            page: 1,
            perPage: perPage,
            search: search,
            status: statusFilter,
          ),
        );
    final page = await result.asFuture();

    return SupportTicketsState(
      tickets: page.tickets,
      hasMore: page.hasMore,
      page: 1,
      search: search,
      statusFilter: statusFilter,
      // Only an unfiltered-by-status fetch yields counts that are accurate
      // for every status pill at once — otherwise keep showing the last
      // snapshot that was, rather than a filtered response that would zero
      // out every status but the selected one.
      stats: statusFilter == null ? page.stats : previousStats,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));

    try {
      final nextPage = current.page + 1;
      final result = await ref
          .read(listSupportTicketsUseCaseProvider)
          .call(
            ListSupportTicketsQuery(
              page: nextPage,
              perPage: perPage,
              search: current.search,
              status: current.statusFilter,
            ),
          );
      final page = result.dataOrNull;
      if (page == null) {
        if (ref.mounted) {
          state = AsyncData(current.copyWith(isLoadingMore: false));
        }
        return;
      }

      // The vendor may have popped this screen while the request above was
      // still in flight — `supportTicketsProvider` is `autoDispose`, and
      // `_onScroll` fires this without awaiting it, so there's no other
      // signal that the screen is gone. Writing to `state` after disposal
      // throws `UnmountedRefException`; `ref.mounted` is the documented
      // guard for exactly this "did I outlive my own async call" situation.
      // The vendor may have popped this screen while the request above was
      // still in flight — `supportTicketsProvider` is `autoDispose`, and
      // `_onScroll` fires this without awaiting it, so there's no other
      // signal that the screen is gone. Writing to `state` after disposal
      // throws `UnmountedRefException`; `ref.mounted` is the documented
      // guard for exactly this "did I outlive my own async call" situation.
      if (ref.mounted) {
        state = AsyncData(
          current.copyWith(
            tickets: [...current.tickets, ...page.tickets],
            hasMore: page.hasMore,
            page: nextPage,
            isLoadingMore: false,
            stats: current.statusFilter == null ? page.stats : current.stats,
          ),
        );
      }
    } catch (_) {
      // Leave hasMore untouched so scrolling back to the end retries.
      if (ref.mounted) {
        state = AsyncData(current.copyWith(isLoadingMore: false));
      }
    }
  }

  Future<void> refresh() async {
    final current = state.value;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _loadFirstPage(
        search: current?.search ?? '',
        statusFilter: current?.statusFilter,
        previousStats: current?.stats,
      ),
    );
    if (ref.mounted) {
      state = result;
    }
  }

  /// Re-queries from page 1 with a new search term, keeping the current
  /// status filter.
  Future<void> updateSearch(String query) async {
    final current = state.value;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _loadFirstPage(
        search: query,
        statusFilter: current?.statusFilter,
        previousStats: current?.stats,
      ),
    );
    if (ref.mounted) {
      state = result;
    }
  }

  /// Re-queries from page 1 with a new status filter (null = every status),
  /// keeping the current search term.
  Future<void> updateStatusFilter(SupportTicketStatus? status) async {
    final current = state.value;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _loadFirstPage(
        search: current?.search ?? '',
        statusFilter: status,
        previousStats: current?.stats,
      ),
    );
    if (ref.mounted) {
      state = result;
    }
  }
}

final supportTicketsProvider =
    AsyncNotifierProvider.autoDispose<
      SupportTicketsNotifier,
      SupportTicketsState
    >(SupportTicketsNotifier.new);
