import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

import '../../domain/models/order_timeline_entry.dart';
import '../../domain/models/vendor_order.dart';
import '../../domain/models/vendor_orders_page.dart';
import '../contracts/vendor_orders_repository.dart';
import '../../application/orders_queries.dart';

class FetchPendingOrdersUseCase {
  const FetchPendingOrdersUseCase(this._repository);

  final VendorOrdersRepositoryContract _repository;

  Future<AppResult<List<VendorOrder>>> call() {
    return guardAppResult(_repository.fetchPendingOrders);
  }
}

class FetchInProgressOrdersUseCase {
  const FetchInProgressOrdersUseCase(this._repository);

  final VendorOrdersRepositoryContract _repository;

  Future<AppResult<List<VendorOrder>>> call() {
    return guardAppResult(_repository.fetchInProgressOrders);
  }
}

class FetchOrdersLogPageUseCase {
  const FetchOrdersLogPageUseCase(this._repository);

  final VendorOrdersRepositoryContract _repository;

  Future<AppResult<VendorOrdersPage>> call(FetchOrdersLogPageQuery query) {
    return guardAppResult(
      () => _repository.fetchOrdersLogPage(page: query.page),
    );
  }
}

class FetchOrderUseCase {
  const FetchOrderUseCase(this._repository);

  final VendorOrdersRepositoryContract _repository;

  Future<AppResult<VendorOrder?>> call(FetchOrderQuery query) {
    return guardAppResult(() => _repository.fetchOrder(query.orderId.value));
  }
}

class FetchOrderTimelineUseCase {
  const FetchOrderTimelineUseCase(this._repository);

  final VendorOrdersRepositoryContract _repository;

  Future<AppResult<List<OrderTimelineEntry>>> call(
    FetchOrderTimelineQuery query,
  ) {
    return guardAppResult(() => _repository.fetchTimeline(query.orderId.value));
  }
}

class AcceptOrderUseCase {
  const AcceptOrderUseCase(this._repository);

  final VendorOrdersRepositoryContract _repository;

  Future<AppResult<void>> call(UpdateOrderStatusCommand command) {
    return guardAppResult(() => _repository.acceptOrder(command.orderId.value));
  }
}

class RejectOrderUseCase {
  const RejectOrderUseCase(this._repository);

  final VendorOrdersRepositoryContract _repository;

  Future<AppResult<void>> call(UpdateOrderStatusCommand command) {
    return guardAppResult(
      () => _repository.rejectOrder(command.orderId.value, command.reason),
    );
  }
}

class MarkOrderReadyUseCase {
  const MarkOrderReadyUseCase(this._repository);

  final VendorOrdersRepositoryContract _repository;

  Future<AppResult<void>> call(UpdateOrderStatusCommand command) {
    return guardAppResult(() => _repository.markReady(command.orderId.value));
  }
}
