import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/pagination_scroll_controller.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';
import 'package:nowdelivery_vendor_app/features/orders/application/orders_providers.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/contracts/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/coordinators/orders_flow_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/coordinators/orders_flow_providers.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/controllers/orders_log_controller.dart';
import 'package:skeletonizer/skeletonizer.dart';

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
  late final OrdersFlowCoordinator _flowCoordinator = ref.read(
    ordersFlowCoordinatorProvider,
  );

  late final PaginationScrollController _paginationController;
  late OrdersLogController _controller;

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
    _controller = _createController();
    _paginationController = PaginationScrollController(
      loadMoreThreshold: _loadMoreThreshold,
      onLoadMore: _controller.loadMore,
    );
    _controller.initialize();
  }

  @override
  void didUpdateWidget(covariant OrdersLogTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository == widget.repository) {
      return;
    }

    _controller.dispose();
    _controller = _createController();
    _controller.initialize();
  }

  OrdersLogController _createController() {
    return OrdersLogController(
      fetchOrdersLogPage: _fetchOrdersLogPage,
      onMessage: _showMessage,
    );
  }

  @override
  void dispose() {
    _paginationController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    AppToast.showError(context, message);
  }

  void _openDetails(OrderModel order) {
    _flowCoordinator.openOrderDetails(context, order: order, readOnly: true);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final state = _controller.state;

        if (state.isLoading) {
          return const _OrdersLogSkeleton();
        }

        if (state.hasError) {
          return OrderLoadErrorState(
            onRetry: _controller.loadFirstPage,
            isNetworkError: state.isNetworkError,
          );
        }

        if (state.items.isEmpty) {
          return EmptyTab(message: context.translate.ordersEmptyLog);
        }

        return RefreshIndicator(
          onRefresh: _controller.loadFirstPage,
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
              return OrderLogCard(
                key: ValueKey(order.uuid),
                order: order,
                onDetails: () => _openDetails(order),
              );
            },
          ),
        );
      },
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
