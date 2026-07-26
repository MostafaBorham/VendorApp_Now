import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';

import '../../application/support_tickets_providers.dart';
import '../../application/support_tickets_queries.dart';
import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_tickets_stats.dart';

export '../../application/support_tickets_providers.dart'
    show vendorSupportTicketsRepositoryProvider;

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

  final bool isLoadingMore;

  final String search;

  final SupportTicketStatus? statusFilter;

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

class SupportTicketsNotifier extends AsyncNotifier<SupportTicketsState> {
  static const int perPage = 20;
  int _queryGeneration = 0;

  @override
  Future<SupportTicketsState> build() {
    final generation = _beginQueryGeneration();
    return _loadFirstPage(
      search: '',
      statusFilter: null,
      previousStats: null,
      generation: generation,
    );
  }

  Future<SupportTicketsState> _loadFirstPage({
    required String search,
    required SupportTicketStatus? statusFilter,
    required SupportTicketsStats? previousStats,
    required int generation,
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
    _throwIfStale(generation);

    return SupportTicketsState(
      tickets: page.tickets,
      hasMore: page.hasMore,
      page: 1,
      search: search,
      statusFilter: statusFilter,

      stats: statusFilter == null ? page.stats : previousStats,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }
    final generation = _queryGeneration;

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
        if (_isActiveGeneration(generation)) {
          state = AsyncData(current.copyWith(isLoadingMore: false));
        }
        return;
      }

      if (_isActiveGeneration(generation)) {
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
      if (_isActiveGeneration(generation)) {
        state = AsyncData(current.copyWith(isLoadingMore: false));
      }
    }
  }

  Future<void> refresh() async {
    final current = state.value;
    final generation = _beginQueryGeneration();
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _loadFirstPage(
        search: current?.search ?? '',
        statusFilter: current?.statusFilter,
        previousStats: current?.stats,
        generation: generation,
      ),
    );
    if (_isActiveGeneration(generation)) {
      state = result;
    }
  }

  Future<void> updateSearch(String query) async {
    final current = state.value;
    final generation = _beginQueryGeneration();
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _loadFirstPage(
        search: query,
        statusFilter: current?.statusFilter,
        previousStats: current?.stats,
        generation: generation,
      ),
    );
    if (_isActiveGeneration(generation)) {
      state = result;
    }
  }

  Future<void> updateStatusFilter(SupportTicketStatus? status) async {
    final current = state.value;
    final generation = _beginQueryGeneration();
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _loadFirstPage(
        search: current?.search ?? '',
        statusFilter: status,
        previousStats: current?.stats,
        generation: generation,
      ),
    );
    if (_isActiveGeneration(generation)) {
      state = result;
    }
  }

  int _beginQueryGeneration() => ++_queryGeneration;

  bool _isActiveGeneration(int generation) {
    return ref.mounted && generation == _queryGeneration;
  }

  void _throwIfStale(int generation) {
    if (!_isActiveGeneration(generation)) {
      throw _StaleSupportTicketsRequest();
    }
  }
}

final supportTicketsProvider =
    AsyncNotifierProvider.autoDispose<
      SupportTicketsNotifier,
      SupportTicketsState
    >(SupportTicketsNotifier.new);

class _StaleSupportTicketsRequest implements Exception {}
