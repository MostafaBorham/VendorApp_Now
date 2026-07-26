import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/orders/application/orders_providers.dart';
import 'package:nowdelivery_vendor_app/features/orders/application/orders_queries.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/contracts/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/mappers/vendor_order_view_mapper.dart';
import 'order_log_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

class OrdersLogTab extends ConsumerStatefulWidget {
  const OrdersLogTab({super.key, this.repository});

  final VendorOrdersRepositoryContract? repository;

  @override
  ConsumerState<OrdersLogTab> createState() => _OrdersLogTabState();
}

class _OrdersLogTabState extends ConsumerState<OrdersLogTab>
    with AutomaticKeepAliveClientMixin {
  static const double _loadMoreThreshold = 300;

  final ScrollController _scrollController = ScrollController();
  int _requestGeneration = 0;

  List<OrderModel> _orders = [];
  int _currentPage = 1;
  bool _hasMore = false;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasError = false;
  bool _isNetworkError = false;

  FetchOrdersLogPageUseCase get _fetchOrdersLogPage {
    final repository = widget.repository;
    if (repository != null) {
      return FetchOrdersLogPageUseCase(repository);
    }
    return ref.read(fetchOrdersLogPageUseCaseProvider);
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadOrders();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      _loadMore();
    }
  }

  Future<void> _loadOrders() async {
    final generation = ++_requestGeneration;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final result = await _fetchOrdersLogPage(
        const FetchOrdersLogPageQuery(page: 1),
      );
      final page = result.dataOrNull;
      final failure = result.failureOrNull;
      if (!_isActiveGeneration(generation)) return;
      if (page == null) {
        setState(() {
          _hasError = true;
          _isNetworkError = failure?.isNetworkFailure ?? false;
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _orders = page.orders.map(VendorOrderViewMapper.toOrderModel).toList();
        _currentPage = 1;
        _hasMore = page.hasMore;
        _isLoading = false;
      });
    } catch (e) {
      if (!_isActiveGeneration(generation)) return;
      setState(() {
        _hasError = true;
        _isNetworkError =
            (e is VendorOrdersException && e.isNetworkFailure) ||
            (e is AppFailure && e.isNetworkFailure);
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || _hasError || !_hasMore) return;
    final generation = _requestGeneration;

    setState(() => _isLoadingMore = true);

    final nextPage = _currentPage + 1;
    try {
      final result = await _fetchOrdersLogPage(
        FetchOrdersLogPageQuery(page: nextPage),
      );
      final page = result.dataOrNull;
      if (!_isActiveGeneration(generation)) return;
      if (page == null) {
        setState(() => _isLoadingMore = false);
        return;
      }

      setState(() {
        _orders.addAll(page.orders.map(VendorOrderViewMapper.toOrderModel));
        _currentPage = nextPage;
        _hasMore = page.hasMore;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!_isActiveGeneration(generation)) return;
      setState(() => _isLoadingMore = false);
    }
  }

  bool _isActiveGeneration(int generation) {
    return mounted && generation == _requestGeneration;
  }

  void _openDetails(OrderModel order) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)));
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
      return OrderLoadErrorState(
        onRetry: _loadOrders,
        isNetworkError: _isNetworkError,
      );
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

class _OrdersLogSkeleton extends StatelessWidget {
  const _OrdersLogSkeleton();

  static const int _itemCount = 3;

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
