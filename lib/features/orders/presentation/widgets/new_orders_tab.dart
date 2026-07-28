import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/widgets/action_toast.dart';
import 'package:nowdelivery_vendor_app/features/orders/application/orders_providers.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/contracts/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/coordinators/orders_flow_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/pages/order_details_screen.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/viewmodels/new_orders_controller.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'new_order_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

class NewOrdersTab extends ConsumerStatefulWidget {
  const NewOrdersTab({
    super.key,
    this.repository,
    this.onCountChanged,
    this.isActive = true,
  });

  final VendorOrdersRepositoryContract? repository;
  final ValueChanged<int>? onCountChanged;
  final bool isActive;

  @override
  ConsumerState<NewOrdersTab> createState() => _NewOrdersTabState();
}

class _NewOrdersTabState extends ConsumerState<NewOrdersTab>
    with AutomaticKeepAliveClientMixin {
  static const OrdersFlowCoordinator _flowCoordinator = OrdersFlowCoordinator(
    navigator: AppNavigator(),
  );
  final Set<String> _openingDetailsUuids = <String>{};
  late NewOrdersController _controller;

  FetchPendingOrdersUseCase get _fetchPendingOrders {
    final repository = widget.repository;
    if (repository != null) {
      return FetchPendingOrdersUseCase(repository);
    }
    return ref.read(fetchPendingOrdersUseCaseProvider);
  }

  FetchOrderUseCase get _fetchOrder {
    final repository = widget.repository;
    if (repository != null) {
      return FetchOrderUseCase(repository);
    }
    return ref.read(fetchOrderUseCaseProvider);
  }

  AcceptOrderUseCase get _acceptOrder {
    final repository = widget.repository;
    if (repository != null) {
      return AcceptOrderUseCase(repository);
    }
    return ref.read(acceptOrderUseCaseProvider);
  }

  RejectOrderUseCase get _rejectOrder {
    final repository = widget.repository;
    if (repository != null) {
      return RejectOrderUseCase(repository);
    }
    return ref.read(rejectOrderUseCaseProvider);
  }

  @override
  void initState() {
    super.initState();
    _controller = _createController();
    _controller.initialize(isActive: widget.isActive);
  }

  @override
  void didUpdateWidget(covariant NewOrdersTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository ||
        oldWidget.onCountChanged != widget.onCountChanged) {
      _controller.dispose();
      _controller = _createController();
      _controller.initialize(isActive: widget.isActive);
      return;
    }

    if (oldWidget.isActive != widget.isActive) {
      _controller.setActive(widget.isActive);
    }
  }

  NewOrdersController _createController() {
    return NewOrdersController(
      fetchPendingOrders: _fetchPendingOrders,
      fetchOrder: _fetchOrder,
      acceptOrder: _acceptOrder,
      rejectOrder: _rejectOrder,
      actionErrorMessage: '',
      networkActionErrorMessage: '',
      onMessage: _showMessage,
      onCountChanged: widget.onCountChanged,
    );
  }

  void _showMessage(String message) {
    ActionToast.show(context, message);
  }

  Future<void> _openDetails(OrderModel order) async {
    if (!_openingDetailsUuids.add(order.uuid)) {
      return;
    }

    final OrderDecision? decision;
    try {
      decision = await _flowCoordinator.openOrderDetails(
        context,
        order: order,
        showItemAvailability: true,
      );
    } finally {
      _openingDetailsUuids.remove(order.uuid);
    }

    if (!mounted || decision == null) {
      return;
    }

    switch (decision) {
      case OrderDecision.approved:
        await _controller.approve(order);
      case OrderDecision.rejected:
        await _confirmReject(order);
    }
  }

  Future<void> _confirmReject(OrderModel order) async {
    if (_controller.isProcessing(order)) {
      return;
    }

    final reason = await _flowCoordinator.requestRejectReason(context);
    if (!mounted || reason == null) {
      return;
    }

    await _controller.reject(order, reason);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    _controller.updateMessages(
      actionErrorMessage: context.translate.orderActionErrorMessage,
      networkActionErrorMessage:
          context.translate.orderActionErrorMessageNetwork,
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final state = _controller.state;
        if (state.isLoading) {
          return const _NewOrdersSkeleton();
        }

        if (state.hasError) {
          return OrderLoadErrorState(
            onRetry: _controller.loadOrders,
            isNetworkError: state.isNetworkError,
          );
        }

        if (state.orders.isEmpty) {
          return EmptyTab(message: context.translate.ordersEmptyNew);
        }

        return RefreshIndicator(
          onRefresh: _controller.loadOrders,
          child: OrdersList(
            itemCount: state.orders.length,
            itemBuilder: (context, index) {
              final order = state.orders[index];
              return NewOrderCard(
                key: ValueKey(order.uuid),
                order: order,
                onApprove: () => _controller.approve(order),
                onReject: () => _confirmReject(order),
                onDetails: () => _openDetails(order),
                onExpired: () => _controller.handleExpired(order),
                isProcessing: _controller.isProcessing(order),
              );
            },
          ),
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class _NewOrdersSkeleton extends StatelessWidget {
  const _NewOrdersSkeleton();

  static const int _itemCount = 3;

  static final List<OrderModel> _placeholders = [
    OrderModel(
      orderNumber: '#ORD-00000000',
      location: 'Sample delivery address for the loading skeleton',
      total: 130,
      remaining: const Duration(seconds: 30),
    ),
    OrderModel(
      orderNumber: '#ORD-0000',
      location: 'Shorter address',
      total: 45,
      remaining: const Duration(seconds: 30),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: OrdersList(
        itemCount: _itemCount,
        itemBuilder: (context, index) => NewOrderCard(
          order: _placeholders[index % _placeholders.length],
          onApprove: () {},
          onReject: () {},
          onDetails: () {},
        ),
      ),
    );
  }
}
