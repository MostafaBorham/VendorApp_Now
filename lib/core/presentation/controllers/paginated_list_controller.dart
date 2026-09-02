import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

import 'request_tracking_change_notifier.dart';

class PaginatedItemsPage<T> {
  const PaginatedItemsPage({required this.items, required this.hasMore});

  final List<T> items;
  final bool hasMore;
}

class PaginatedListState<T> {
  const PaginatedListState({
    this.items = const [],
    this.currentPage = 0,
    this.hasMore = false,
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasError = false,
    this.isNetworkError = false,
  });

  final List<T> items;
  final int currentPage;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasError;
  final bool isNetworkError;

  PaginatedListState<T> copyWith({
    List<T>? items,
    int? currentPage,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasError,
    bool? isNetworkError,
  }) {
    return PaginatedListState<T>(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasError: hasError ?? this.hasError,
      isNetworkError: isNetworkError ?? this.isNetworkError,
    );
  }
}

abstract class PaginatedListController<T> extends ChangeNotifier
    with RequestTrackingChangeNotifier {
  PaginatedListState<T> _state = PaginatedListState<T>();
  PaginatedListState<T> get state => _state;

  @protected
  Future<AppResult<PaginatedItemsPage<T>>> fetchPage(int page);

  @protected
  bool isNetworkFailure(Object error) => false;

  @protected
  void onLoadMoreFailed() {}

  /// Called whenever the backing item list is replaced (first page, load-more,
  /// or [mutateItems]) — but not on a bare [refresh] that keeps the same list.
  /// Lets subclasses react to the visible set changing (e.g. update a count).
  @protected
  void onItemsChanged(List<T> items) {}

  Future<void> initialize() {
    return loadFirstPage();
  }

  Future<void> loadFirstPage() async {
    final generation = beginTrackedRequest();
    _emit(
      _state.copyWith(
        isLoading: true,
        isLoadingMore: false,
        hasError: false,
        isNetworkError: false,
      ),
    );

    try {
      final result = await fetchPage(1);
      if (shouldIgnoreTrackedRequest(generation)) {
        return;
      }

      final page = result.dataOrNull;
      final failure = result.failureOrNull;
      if (page == null) {
        _emit(
          _state.copyWith(
            isLoading: false,
            isLoadingMore: false,
            hasError: true,
            isNetworkError: failure?.isNetworkFailure ?? false,
          ),
        );
        return;
      }

      _emit(
        _state.copyWith(
          items: List<T>.unmodifiable(page.items),
          currentPage: 1,
          hasMore: page.hasMore,
          isLoading: false,
          isLoadingMore: false,
          hasError: false,
          isNetworkError: false,
        ),
      );
    } catch (error) {
      if (shouldIgnoreTrackedRequest(generation)) {
        return;
      }

      _emit(
        _state.copyWith(
          isLoading: false,
          isLoadingMore: false,
          hasError: true,
          isNetworkError: isNetworkFailure(error),
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (_state.isLoading ||
        _state.isLoadingMore ||
        _state.hasError ||
        !_state.hasMore) {
      return;
    }

    final generation = beginTrackedRequest();
    final previousState = _state;
    final nextPage = previousState.currentPage + 1;
    _emit(previousState.copyWith(isLoadingMore: true));

    try {
      final result = await fetchPage(nextPage);
      if (shouldIgnoreTrackedRequest(generation)) {
        return;
      }

      final page = result.dataOrNull;
      if (page == null) {
        _emit(previousState.copyWith(isLoadingMore: false));
        onLoadMoreFailed();
        return;
      }

      _emit(
        previousState.copyWith(
          items: List<T>.unmodifiable([...previousState.items, ...page.items]),
          currentPage: nextPage,
          hasMore: page.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (shouldIgnoreTrackedRequest(generation)) {
        return;
      }

      _emit(previousState.copyWith(isLoadingMore: false));
      onLoadMoreFailed();
    }
  }

  void mutateItems(List<T> Function(List<T> current) transform) {
    _emit(_state.copyWith(items: List<T>.unmodifiable(transform(_state.items))));
  }

  /// Replaces the currently-loaded span in one shot — used when re-fetching all
  /// loaded pages together (e.g. a periodic refresh that pulls `pageCount` pages
  /// in a single request) rather than page-by-page. Keeps the list at
  /// [pageCount] so the next scroll continues from the right page.
  @protected
  void replaceLoadedPages(
    PaginatedItemsPage<T> page, {
    required int pageCount,
  }) {
    _emit(
      _state.copyWith(
        items: List<T>.unmodifiable(page.items),
        currentPage: pageCount,
        hasMore: page.hasMore,
        isLoading: false,
        isLoadingMore: false,
        hasError: false,
        isNetworkError: false,
      ),
    );
  }

  void refresh() {
    _emit(_state);
  }

  @protected
  void _emit(PaginatedListState<T> nextState) {
    if (isDisposed) {
      return;
    }

    final previousItems = _state.items;
    _state = nextState;
    notifyListenersIfActive();

    if (!identical(previousItems, nextState.items)) {
      onItemsChanged(nextState.items);
    }
  }
}
