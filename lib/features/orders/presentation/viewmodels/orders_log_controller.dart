import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/paginated_list_controller.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_queries.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/mappers/vendor_order_view_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';

class OrdersLogController extends PaginatedListController<OrderModel> {
  OrdersLogController({
    required this.fetchOrdersLogPage,
    this.loadMoreFailedMessage,
    this.onMessage,
  });

  final FetchOrdersLogPageUseCase fetchOrdersLogPage;
  final ValueChanged<String>? onMessage;
  String? loadMoreFailedMessage;

  void updateMessages({String? loadMoreFailedMessage}) {
    this.loadMoreFailedMessage = loadMoreFailedMessage;
  }

  @override
  Future<AppResult<PaginatedItemsPage<OrderModel>>> fetchPage(int page) async {
    final result = await fetchOrdersLogPage(
      FetchOrdersLogPageQuery(page: page),
    );
    return result.when(
      success: (value) => AppSuccess(
        PaginatedItemsPage<OrderModel>(
          items: value.orders
              .map(VendorOrderViewMapper.toOrderModel)
              .toList(growable: false),
          hasMore: value.hasMore,
        ),
      ),
      failure: AppFailureResult.new,
    );
  }

  @override
  bool isNetworkFailure(Object error) {
    return (error is VendorOrdersException && error.isNetworkFailure) ||
        (error is AppFailure && error.isNetworkFailure);
  }

  @override
  void onLoadMoreFailed() {
    final message = loadMoreFailedMessage;
    if (message == null || message.trim().isEmpty) {
      return;
    }

    onMessage?.call(message);
  }
}
