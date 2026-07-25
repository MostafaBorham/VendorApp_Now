import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'order_log_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

/// Tab: the vendor's order history — every order they rejected, every order
/// the customer cancelled, plus every order a driver has confirmed picking
/// up (on_the_way and beyond).
///
/// Unlike the other two tabs, this history only ever grows, so it pages in
/// on demand as the vendor scrolls (see [_onScroll]/[_loadMore]) rather than
/// eagerly fetching the whole thing up front.
class OrdersLogTab extends StatefulWidget {
  const OrdersLogTab({super.key, this.repository});

  /// Test-only injection seam.
  final VendorOrdersRepository? repository;

  @override
  State<OrdersLogTab> createState() => _OrdersLogTabState();
}

class _OrdersLogTabState extends State<OrdersLogTab>
    with AutomaticKeepAliveClientMixin {
  late final VendorOrdersRepository _repository =
      widget.repository ?? VendorOrdersRepository();

  /// How close to the bottom (in pixels) the vendor must scroll before the
  /// next page is requested — close enough that it feels seamless, far
  /// enough that the page is likely to arrive before they actually reach
  /// the end of the list.
  static const double _loadMoreThreshold = 300;

  final ScrollController _scrollController = ScrollController();

  List<OrderModel> _orders = [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  bool _isNetworkError = false;
  bool _didFetchInitialOrders = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didFetchInitialOrders) {
      _didFetchInitialOrders = true;
      _scrollController.addListener(_onScroll);
      _loadOrders();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    if (widget.repository == null) {
      _repository.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      _loadMore();
    }
  }

  /// Resets to the first page — the initial load, a pull-to-refresh, or the
  /// error state's retry.
  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final result = await _repository.fetchOrdersLogPage(page: 1);

      if (!mounted) return;
      setState(() {
        _orders = result.orders.map(VendorOrderMapper.toOrderModel).toList();
        _currentPage = 1;
        _hasMore = result.hasMore;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isNetworkError = e is VendorOrdersException && e.isNetworkFailure;
        _isLoading = false;
      });
    }
  }

  /// Fetches the next page and appends it — triggered by [_onScroll] nearing
  /// the end of the list.
  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || _hasError || !_hasMore) return;

    setState(() => _isLoadingMore = true);

    final nextPage = _currentPage + 1;
    try {
      final result = await _repository.fetchOrdersLogPage(page: nextPage);

      if (!mounted) return;
      setState(() {
        _orders.addAll(result.orders.map(VendorOrderMapper.toOrderModel));
        _currentPage = nextPage;
        _hasMore = result.hasMore;
        _isLoadingMore = false;
      });
    } catch (_) {
      // Quiet failure: the next scroll-triggered attempt (or a manual
      // pull-to-refresh) retries. This is a background continuation of an
      // already-successful load — surfacing a full error state here would
      // be disruptive mid-scroll for what the vendor already sees plenty of.
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
    }
  }

  void _openDetails(OrderModel order) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
    );
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading) {
      return const _OrdersLogSkeleton();
    }

    if (_hasError) {
      return OrderLoadErrorState(onRetry: _loadOrders, isNetworkError: _isNetworkError);
    }

    if (_orders.isEmpty) {
      return EmptyTab(message: context.translate.ordersEmptyLog);
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: OrdersList(
        controller: _scrollController,
        itemCount: _orders.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _orders.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            );
          }

          final order = _orders[index];
          return OrderLogCard(
            key: ValueKey(order.uuid),
            order: order,
            onDetails: () => _openDetails(order),
          );
        },
      ),
    );
  }
}

/// Shown while the order-history first fetch is in flight — the real
/// [OrderLogCard] filled with placeholder content and shaded by
/// [Skeletonizer], rather than a generic spinner, so the loading screen
/// already previews the shape of what's coming.
class _OrdersLogSkeleton extends StatelessWidget {
  const _OrdersLogSkeleton();

  static const int _itemCount = 3;

  // Two placeholder orders, alternated, so the shaded bones aren't all
  // identically sized — closer to how real orders actually vary.
  static const List<OrderModel> _placeholders = [
    OrderModel(
      status: 'delivered',
      orderNumber: '#ORD-00000000',
      location: 'Sample delivery address for the loading skeleton',
      total: 130,
    ),
    OrderModel(
      status: 'delivered',
      orderNumber: '#ORD-0000',
      location: 'Shorter address',
      total: 45,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: OrdersList(
        itemCount: _itemCount,
        itemBuilder: (context, index) => OrderLogCard(
          order: _placeholders[index % _placeholders.length],
          onDetails: () {},
        ),
      ),
    );
  }
}
