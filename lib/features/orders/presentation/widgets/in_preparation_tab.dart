import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';
import 'package:nowdelivery_vendor_app/features/orders/di/orders_providers.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/repositories/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/coordinators/orders_flow_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/coordinators/orders_flow_providers.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/screens/order_details_screen.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/controllers/in_preparation_orders_controller.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'in_preparation_order_card.dart';
import 'order_model.dart';
import 'orders_tab_views.dart';

class InPreparationTab extends ConsumerStatefulWidget {
  const InPreparationTab({
    super.key,
    this.repository,
    this.onCountChanged,
    this.isActive = true,
  });

  final VendorOrdersRepository? repository;
  final ValueChanged<int>? onCountChanged;
  final bool isActive;

  @override
  ConsumerState<InPreparationTab> createState() => _InPreparationTabState();
}

class _InPreparationTabState extends ConsumerState<InPreparationTab>
    with AutomaticKeepAliveClientMixin {
  late final OrdersFlowCoordinator _flowCoordinator = ref.read(
    ordersFlowCoordinatorProvider,
  );
  final Set<String> _openingDetailsUuids = <String>{};
  late InPreparationOrdersController _controller;

  FetchInProgressOrdersUseCase get _fetchInProgressOrders {
    final repository = widget.repository;
    if (repository != null) {
      return FetchInProgressOrdersUseCase(repository);
    }
    return ref.read(fetchInProgressOrdersUseCaseProvider);
  }

  MarkOrderReadyUseCase get _markOrderReadyUseCase {
    final repository = widget.repository;
    if (repository != null) {
      return MarkOrderReadyUseCase(repository);
    }
    return ref.read(markOrderReadyUseCaseProvider);
  }

  MarkOrderPreparingUseCase get _markOrderPreparingUseCase {
    final repository = widget.repository;
    if (repository != null) {
      return MarkOrderPreparingUseCase(repository);
    }
    return ref.read(markOrderPreparingUseCaseProvider);
  }

  @override
  void initState() {
    super.initState();
    _controller = _createController();
    _controller.initialize(isActive: widget.isActive);
  }

  @override
  void didUpdateWidget(covariant InPreparationTab oldWidget) {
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

  InPreparationOrdersController _createController() {
    return InPreparationOrdersController(
      fetchInProgressOrders: _fetchInProgressOrders,
      markOrderReady: _markOrderReadyUseCase,
      markOrderPreparing: _markOrderPreparingUseCase,
      actionErrorMessage: '',
      networkActionErrorMessage: '',
      onMessage: _showMessage,
      onCountChanged: widget.onCountChanged,
    );
  }

  void _showMessage(String message) {
    AppToast.showError(context, message);
  }

  Future<void> _openDetails(
    OrderModel order, {
    required bool waitingForCourier,
  }) async {
    if (!_openingDetailsUuids.add(order.uuid)) {
      return;
    }

    final OrderDecision? decision;
    try {
      decision = await _flowCoordinator.openOrderDetails(
        context,
        order: order,
        inPreparation: true,
        waitingForCourier: waitingForCourier,
      );
    } finally {
      _openingDetailsUuids.remove(order.uuid);
    }

    if (!mounted || decision != OrderDecision.approved) {
      return;
    }

    await _controller.markReady(order);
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
          return const _InPreparationSkeleton();
        }

        if (state.hasError) {
          return OrderLoadErrorState(
            onRetry: _controller.loadOrders,
            isNetworkError: state.isNetworkError,
          );
        }

        if (state.orders.isEmpty) {
          return EmptyTab(message: context.translate.ordersEmptyInPreparation);
        }

        return RefreshIndicator(
          onRefresh: _controller.loadOrders,
          child: OrdersList(
            itemCount: state.orders.length,
            itemBuilder: (context, index) {
              final order = state.orders[index];
              final waitingForCourier = order.status == 'ready';
              return InPreparationOrderCard(
                key: ValueKey(order.uuid),
                order: order,
                waitingForCourier: waitingForCourier,
                onReadyForDelivery: () => _controller.markPreparing(order),
                onDetails: () =>
                    _openDetails(order, waitingForCourier: waitingForCourier),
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

class _InPreparationSkeleton extends StatelessWidget {
  const _InPreparationSkeleton();

  static const int _itemCount = 3;

  static const List<OrderModel> _placeholders = [
    OrderModel(
      orderNumber: '#ORD-00000000',
      location: 'Sample delivery address for the loading skeleton',
      total: 130,
    ),
    OrderModel(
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
        itemBuilder: (context, index) => InPreparationOrderCard(
          order: _placeholders[index % _placeholders.length],
          onReadyForDelivery: () {},
          onDetails: () {},
        ),
      ),
    );
  }
}
