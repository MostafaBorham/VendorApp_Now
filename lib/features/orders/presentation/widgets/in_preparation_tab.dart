import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/pagination_scroll_controller.dart';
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
  static const double _loadMoreThreshold = 300;

  late final OrdersFlowCoordinator _flowCoordinator = ref.read(
    ordersFlowCoordinatorProvider,
  );
  final Set<String> _openingDetailsUuids = <String>{};

  late InPreparationOrdersController _controller;
  late final PaginationScrollController _paginationController;

  /// The 20s auto-refresh timer starts the first time the vendor opens this tab
  /// (not when it is merely constructed off-screen) and then keeps ticking for
  /// as long as the view is alive.
  bool _autoRefreshStarted = false;

  FetchInProgressOrdersPageUseCase get _fetchInProgressOrdersPage {
    final repository = widget.repository;
    if (repository != null) {
      return FetchInProgressOrdersPageUseCase(repository);
    }
    return ref.read(fetchInProgressOrdersPageUseCaseProvider);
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
    _paginationController = PaginationScrollController(
      loadMoreThreshold: _loadMoreThreshold,
      onLoadMore: () => _controller.loadMore(),
    );
    _controller.initialize();
    _ensureAutoRefreshStarted();
  }

  @override
  void didUpdateWidget(covariant InPreparationTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository ||
        oldWidget.onCountChanged != widget.onCountChanged) {
      _autoRefreshStarted = false;
      _controller.dispose();
      _controller = _createController();
      _controller.initialize();
      _ensureAutoRefreshStarted();
      return;
    }

    _ensureAutoRefreshStarted();
  }

  /// Kicks off the auto-refresh timer the first time the tab becomes active.
  /// The initial list load already happened in [initState]; refreshes from then
  /// on are the timer's job, so there is no extra fetch on activation.
  void _ensureAutoRefreshStarted() {
    if (_autoRefreshStarted || !widget.isActive) {
      return;
    }
    _autoRefreshStarted = true;
    _controller.startAutoRefresh();
  }

  Future<void> _onPullToRefresh() async {
    // Reset the 20s countdown immediately so it runs afresh from this refresh.
    _autoRefreshStarted = true;
    _controller.resetAutoRefresh();
    await _controller.loadFirstPage();
  }

  InPreparationOrdersController _createController() {
    return InPreparationOrdersController(
      fetchInProgressOrdersPage: _fetchInProgressOrdersPage,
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
    _paginationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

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
            onRetry: _controller.loadFirstPage,
            isNetworkError: state.isNetworkError,
          );
        }

        if (state.items.isEmpty) {
          return EmptyTab(message: context.translate.ordersEmptyInPreparation);
        }

        return RefreshIndicator(
          onRefresh: _onPullToRefresh,
          child: OrdersList(
            controller: _paginationController.scrollController,
            itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= state.items.length) {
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

              final order = state.items[index];
              final waitingForCourier = order.status == 'ready';
              return InPreparationOrderCard(
                key: ValueKey(order.uuid),
                order: order,
                waitingForCourier: waitingForCourier,
                onReadyForDelivery: () => _controller.markReady(order),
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
