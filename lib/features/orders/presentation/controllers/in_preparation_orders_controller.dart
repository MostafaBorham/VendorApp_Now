import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/paginated_list_controller.dart';
import 'package:nowdelivery_vendor_app/core/presentation/messaging/failure_message_resolver.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/vendor_orders_page.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_queries.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/mappers/vendor_order_view_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';

/// In-preparation orders as an infinite-scroll paginated list: the first page
/// loads on entry, further pages load as the vendor scrolls, and pull-to-refresh
/// reloads from page 1. Marking an order ready/preparing is an optimistic local
/// update — it never refetches the whole list.
///
/// While the tab is open a 20s auto-refresh timer re-pulls every page loaded so
/// far in a *single* request (`per_page = loadedPages * pageSize`) so the whole
/// visible list stays fresh without re-paging or disturbing the scroll position.
class InPreparationOrdersController extends PaginatedListController<OrderModel> {
  InPreparationOrdersController({
    required this.fetchInProgressOrdersPage,
    required this.markOrderReady,
    required this.markOrderPreparing,
    required this.actionErrorMessage,
    required this.networkActionErrorMessage,
    required this.onMessage,
    this.loadMoreFailedMessage,
    this.onCountChanged,
  });

  /// Page size for a single scroll page. The auto-refresh multiplies it by the
  /// number of loaded pages to pull them all back in one request.
  static const int pageSize = 10;
  static const Duration autoRefreshInterval = Duration(seconds: 20);

  final FetchInProgressOrdersPageUseCase fetchInProgressOrdersPage;
  final MarkOrderReadyUseCase markOrderReady;
  final MarkOrderPreparingUseCase markOrderPreparing;
  final ValueChanged<String> onMessage;
  final ValueChanged<int>? onCountChanged;
  String actionErrorMessage;
  String networkActionErrorMessage;
  String? loadMoreFailedMessage;

  final Set<String> _processing = <String>{};
  Timer? _autoRefreshTimer;

  /// Total in-preparation orders as reported by the backend's pagination block,
  /// so the tab badge is accurate from the first page without loading them all.
  /// Falls back to the number of loaded orders when the backend omits it.
  int? _serverTotal;

  void updateMessages({
    required String actionErrorMessage,
    required String networkActionErrorMessage,
    String? loadMoreFailedMessage,
  }) {
    this.actionErrorMessage = actionErrorMessage;
    this.networkActionErrorMessage = networkActionErrorMessage;
    this.loadMoreFailedMessage = loadMoreFailedMessage;
  }

  @override
  Future<AppResult<PaginatedItemsPage<OrderModel>>> fetchPage(int page) async {
    final result = await fetchInProgressOrdersPage(
      FetchInProgressOrdersPageQuery(page: page, perPage: pageSize),
    );
    return result.when(
      success: (value) {
        _serverTotal = value.total;
        return AppSuccess(_toItemsPage(value));
      },
      failure: AppFailureResult.new,
    );
  }

  PaginatedItemsPage<OrderModel> _toItemsPage(VendorOrdersPage value) {
    return PaginatedItemsPage<OrderModel>(
      items: value.orders
          .map(VendorOrderViewMapper.toOrderModel)
          .toList(growable: false),
      hasMore: value.hasMore,
    );
  }

  // --- Auto-refresh -------------------------------------------------------

  /// Starts (or restarts) the 20s auto-refresh timer. The first tick fires a
  /// full interval from now, so calling this on pull-to-refresh resets the
  /// countdown.
  void startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(
      autoRefreshInterval,
      (_) => autoRefresh(),
    );
  }

  /// Resets the countdown so the next auto-refresh is a full interval away.
  void resetAutoRefresh() => startAutoRefresh();

  void stopAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = null;
  }

  /// Re-pulls every loaded page in a single request and swaps the visible list
  /// for the fresh data, leaving the scroll position and page count intact.
  /// Skipped while nothing is loaded, a load is in flight, or an order action is
  /// mid-flight — it simply waits for the next tick.
  Future<void> autoRefresh() async {
    final pageCount = state.currentPage;
    if (isDisposed ||
        pageCount < 1 ||
        state.isLoading ||
        state.isLoadingMore ||
        _processing.isNotEmpty) {
      return;
    }

    final generation = beginTrackedRequest();
    final result = await fetchInProgressOrdersPage(
      FetchInProgressOrdersPageQuery(page: 1, perPage: pageCount * pageSize),
    );
    if (shouldIgnoreTrackedRequest(generation)) {
      return;
    }

    final value = result.dataOrNull;
    if (value == null) {
      // Stay silent on a failed background refresh — the list stays as-is.
      return;
    }

    _serverTotal = value.total;
    replaceLoadedPages(_toItemsPage(value), pageCount: pageCount);
  }

  @override
  bool isNetworkFailure(Object error) {
    return (error is VendorOrdersException && error.isNetworkFailure) ||
        (error is AppFailure && error.isNetworkFailure);
  }

  @override
  void onLoadMoreFailed() {
    final message = loadMoreFailedMessage;
    if (message == null || message.trim().isEmpty) {
      return;
    }
    onMessage(message);
  }

  @override
  void onItemsChanged(List<OrderModel> items) {
    onCountChanged?.call(_serverTotal ?? items.length);
  }

  bool isProcessing(OrderModel order) => _processing.contains(order.uuid);

  Future<void> markReady(OrderModel order) =>
      _updateStatus(order, markOrderReady.call, 'ready');

  Future<void> markPreparing(OrderModel order) =>
      _updateStatus(order, markOrderPreparing.call, 'preparing');

  Future<void> _updateStatus(
    OrderModel order,
    Future<AppResult<void>> Function(UpdateOrderStatusCommand command) action,
    String nextStatus,
  ) async {
    if (!_beginProcessing(order.uuid)) {
      return;
    }

    try {
      final result = await action(
        UpdateOrderStatusCommand(orderId: OrderId.parse(order.uuid)),
      );
      final failure = result.failureOrNull;
      if (failure != null) {
        _endProcessing(order.uuid);
        _showActionError(failure);
        return;
      }

      _applyStatus(order.uuid, nextStatus);
    } catch (error) {
      _endProcessing(order.uuid);
      _showActionError(error);
    }
  }

  bool _beginProcessing(String uuid) {
    if (!_processing.add(uuid)) {
      return false;
    }
    refresh();
    return true;
  }

  void _endProcessing(String uuid) {
    if (_processing.remove(uuid)) {
      refresh();
    }
  }

  void _applyStatus(String uuid, String status) {
    _processing.remove(uuid);
    mutateItems(
      (items) => items
          .map((order) => order.uuid == uuid ? order.copyWith(status: status) : order)
          .toList(growable: false),
    );
  }

  void _showActionError(Object error) {
    onMessage(
      resolveFailureMessage(
        error,
        FailureMessageSet(
          genericMessage: actionErrorMessage,
          networkMessage: networkActionErrorMessage,
        ),
      ),
    );
  }

  @override
  void dispose() {
    stopAutoRefresh();
    super.dispose();
  }
}
