import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'new_order_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';
import 'request_denied_sheet.dart';

/// Tab: the list of new orders awaiting confirmation.
///
/// Fetches the vendor's pending orders from the backend. Approving or
/// rejecting an order calls the corresponding backend action and drops it
/// from the list on success; promoting it into the "In Preparation" tab
/// belongs in that tab's own fetch, so it is left out here.
class NewOrdersTab extends StatefulWidget {
  const NewOrdersTab({super.key, this.repository});

  /// Test-only injection seam.
  final VendorOrdersRepository? repository;

  @override
  State<NewOrdersTab> createState() => _NewOrdersTabState();
}

class _NewOrdersTabState extends State<NewOrdersTab>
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
      final orders = await _repository.fetchPendingOrders();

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

  /// Orders with an approve/reject action currently in flight — guards
  /// against a double tap firing a second, overlapping request for the same
  /// order while the first hasn't resolved yet.
  final Set<String> _processingOrderUuids = {};

  bool _isProcessing(OrderModel order) => _processingOrderUuids.contains(order.uuid);

  void _remove(OrderModel order) => setState(() {
    _orders.remove(order);
    _processingOrderUuids.remove(order.uuid);
  });

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _approve(OrderModel order) async {
    if (_isProcessing(order)) return;
    setState(() => _processingOrderUuids.add(order.uuid));

    try {
      await _repository.acceptOrder(order.uuid);
      if (!mounted) return;
      _remove(order);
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

  /// Opens the order-details screen and applies the same approve/reject
  /// handling the card's own buttons use, once the vendor acts there.
  Future<void> _openDetails(OrderModel order) async {
    final decision = await Navigator.of(context).push<OrderDecision>(
      MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)),
    );
    if (!mounted || decision == null) return;

    switch (decision) {
      case OrderDecision.approved:
        await _approve(order);
      case OrderDecision.rejected:
        await _confirmReject(order);
    }
  }

  /// Prompts for a denial reason; removes the order only when the vendor
  /// confirms with "Denial" and the backend accepts the rejection.
  ///
  /// The in-flight guard only spans the network call, not the time spent
  /// choosing a reason on the sheet — that wait can be arbitrarily long and
  /// the sheet's own modal barrier already prevents a second tap reaching
  /// the card underneath while it's open.
  Future<void> _confirmReject(OrderModel order) async {
    if (_isProcessing(order)) return;

    final reason = await showRequestDeniedSheet(context);
    if (!mounted || reason == null) return;
    if (_isProcessing(order)) return;
    setState(() => _processingOrderUuids.add(order.uuid));

    try {
      await _repository.rejectOrder(
        order.uuid,
        reason.isEmpty ? null : reason,
      );
      if (!mounted) return;
      _remove(order);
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
      return EmptyTab(message: context.translate.ordersEmptyNew);
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: OrdersList(
        itemCount: _orders.length,
        itemBuilder: (context, index) {
          final order = _orders[index];
          return NewOrderCard(
            key: ValueKey(order.uuid),
            order: order,
            onApprove: () => _approve(order),
            onReject: () => _confirmReject(order),
            onDetails: () => _openDetails(order),
            isProcessing: _isProcessing(order),
          );
        },
      ),
    );
  }
}

/// Shown when the vendor's pending orders fail to load.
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
