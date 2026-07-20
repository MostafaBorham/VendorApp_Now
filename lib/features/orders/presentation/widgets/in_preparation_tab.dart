import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'in_preparation_order_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

/// Tab: the list of orders being prepared (accepted, preparing or already
/// marked ready) — waiting on a delivery man to pick them up.
///
/// Marking an order "Ready For Delivery" keeps it in this list (it's still
/// in progress until a driver picks it up) but flips its card into the
/// "waiting for courier" state.
class InPreparationTab extends StatefulWidget {
  const InPreparationTab({super.key, this.repository, this.onCountChanged});

  /// Test-only injection seam.
  final VendorOrdersRepository? repository;

  /// Reports the fetched order count up to the tab bar's badge.
  final ValueChanged<int>? onCountChanged;

  @override
  State<InPreparationTab> createState() => _InPreparationTabState();
}

class _InPreparationTabState extends State<InPreparationTab>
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
      final orders = await _repository.fetchInProgressOrders();

      if (!mounted) return;
      setState(() {
        _orders = orders.map(VendorOrderMapper.toOrderModel).toList();
        _isLoading = false;
      });
      widget.onCountChanged?.call(_orders.length);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  /// Orders with a "mark ready" request currently in flight — guards against
  /// a double tap firing a second, overlapping request for the same order.
  final Set<String> _processingOrderUuids = {};

  bool _isProcessing(OrderModel order) => _processingOrderUuids.contains(order.uuid);

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// The order stays in this tab once marked ready (it's still "in
  /// progress" until picked up), so only its local status is flipped to
  /// `ready` rather than removed or the whole list refetched from the
  /// network.
  Future<void> _markReady(OrderModel order) async {
    if (_isProcessing(order)) return;
    setState(() => _processingOrderUuids.add(order.uuid));

    try {
      await _repository.markReady(order.uuid);
      if (!mounted) return;
      setState(() {
        final index = _orders.indexWhere((o) => o.uuid == order.uuid);
        if (index != -1) {
          _orders[index] = _orders[index].copyWith(status: 'ready');
        }
        _processingOrderUuids.remove(order.uuid);
      });
    } on VendorOrdersException {
      if (!mounted) return;
      setState(() => _processingOrderUuids.remove(order.uuid));
      _showMessage(context.translate.orderActionErrorMessage);
    } catch (_) {
      if (!mounted) return;
      setState(() => _processingOrderUuids.remove(order.uuid));
      _showMessage(context.translate.orderActionErrorMessage);
    }
  }

  /// Opens the order-details screen; in preparation mode it can only ever
  /// return [OrderDecision.approved] (its "Ready for Delivery" action).
  Future<void> _openDetails(OrderModel order, {required bool waitingForCourier}) async {
    final decision = await Navigator.of(context).push<OrderDecision>(
      MaterialPageRoute(
        builder: (_) => OrderDetailsScreen(
          order: order,
          inPreparation: true,
          waitingForCourier: waitingForCourier,
        ),
      ),
    );
    if (!mounted || decision != OrderDecision.approved) return;

    await _markReady(order);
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
      return EmptyTab(message: context.translate.ordersEmptyInPreparation);
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: OrdersList(
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          final waitingForCourier = order.status == 'ready';
          return InPreparationOrderCard(
            key: ValueKey(order.uuid),
            order: order,
            waitingForCourier: waitingForCourier,
            onReadyForDelivery: () => _markReady(order),
            onDetails: () => _openDetails(order, waitingForCourier: waitingForCourier),
            isProcessing: _isProcessing(order),
          );
        },
      ),
    );
  }
}

/// Shown when the vendor's in-progress orders fail to load.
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
