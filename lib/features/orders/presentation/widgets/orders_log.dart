import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'order_log_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

/// Tab: the vendor's order history — every order they rejected, plus every
/// order a driver has confirmed picking up (on_the_way and beyond).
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
      return const Center(child: CircularProgressIndicator());
    }

    if (_hasError) {
      return _ErrorState(onRetry: _loadOrders);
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

/// Shown when the vendor's order log fails to load.
class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CommonText(
            context.translate.ordersLoadErrorTitle,
            fontSize: 20,
            weight: FontWeight.w600,
            color: AppColors.neutral1200,
          ),
          const SizedBox(height: 8),
          CommonText(
            context.translate.ordersLoadErrorMessage,
            fontSize: 15,
            weight: FontWeight.w500,
            color: AppColors.neutral600,
            alignment: TextAlign.center,
          ),
          const SizedBox(height: 12),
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
    );
  }
}
