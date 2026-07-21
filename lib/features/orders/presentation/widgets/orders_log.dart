import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'order_log_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

/// Tab: the vendor's order history — every order they rejected, every order
/// the customer cancelled, plus every order a driver has confirmed picking
/// up (on_the_way and beyond).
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

  List<OrderModel> _orders = [];
  bool _isLoading = true;
  bool _hasError = false;
  bool _didFetchInitialOrders = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didFetchInitialOrders) {
      _didFetchInitialOrders = true;
      _loadOrders();
    }
  }

  @override
  void dispose() {
    if (widget.repository == null) {
      _repository.dispose();
    }
    super.dispose();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final orders = await _repository.fetchOrdersLog();

      if (!mounted) return;
      setState(() {
        _orders = orders.map(VendorOrderMapper.toOrderModel).toList();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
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
      return OrderLoadErrorState(onRetry: _loadOrders);
    }

    if (_orders.isEmpty) {
      return EmptyTab(message: context.translate.ordersEmptyLog);
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: OrdersList(
        itemCount: _orders.length,
        itemBuilder: (context, index) {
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
