import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

import '../../domain/entities/order_timeline_entry.dart';
import '../../domain/entities/vendor_order.dart';
import '../../domain/entities/vendor_orders_page.dart';
import '../repositories/vendor_orders_repository.dart';
import 'orders_queries.dart';

class FetchPendingOrdersUseCase {
  const FetchPendingOrdersUseCase(this._repository);

  final VendorOrdersRepository _repository;

  Future<AppResult<List<VendorOrder>>> call() {
    return guardAppResult(_repository.fetchPendingOrders);
  }
}

class FetchOrdersLogPageUseCase {
  const FetchOrdersLogPageUseCase(this._repository);

  final VendorOrdersRepository _repository;

  Future<AppResult<VendorOrdersPage>> call(FetchOrdersLogPageQuery query) {
    return guardAppResult(
      () => _repository.fetchOrdersLogPage(page: query.page),
    );
  }
}

class FetchInProgressOrdersPageUseCase {
  const FetchInProgressOrdersPageUseCase(this._repository);

  final VendorOrdersRepository _repository;

  Future<AppResult<VendorOrdersPage>> call(
    FetchInProgressOrdersPageQuery query,
  ) {
    return guardAppResult(
      () => _repository.fetchInProgressOrdersPage(
        page: query.page,
        perPage: query.perPage,
      ),
    );
  }
}

class FetchOrderUseCase {
  const FetchOrderUseCase(this._repository);

  final VendorOrdersRepository _repository;

  Future<AppResult<VendorOrder?>> call(FetchOrderQuery query) {
    return guardAppResult(() => _repository.fetchOrder(query.orderId.value));
  }
}

class FetchOrderTimelineUseCase {
  const FetchOrderTimelineUseCase(this._repository);

  final VendorOrdersRepository _repository;

  Future<AppResult<List<OrderTimelineEntry>>> call(
    FetchOrderTimelineQuery query,
  ) {
    return guardAppResult(() => _repository.fetchTimeline(query.orderId.value));
  }
}

class AcceptOrderUseCase {
  const AcceptOrderUseCase(this._repository);

  final VendorOrdersRepository _repository;

  Future<AppResult<void>> call(UpdateOrderStatusCommand command) {
    return guardAppResult(() => _repository.acceptOrder(command.orderId.value));
  }
}

class RejectOrderUseCase {
  const RejectOrderUseCase(this._repository);

  final VendorOrdersRepository _repository;

  Future<AppResult<void>> call(UpdateOrderStatusCommand command) {
    return guardAppResult(
      () => _repository.rejectOrder(command.orderId.value, command.reason),
    );
  }
}

class MarkOrderReadyUseCase {
  const MarkOrderReadyUseCase(this._repository);

  final VendorOrdersRepository _repository;

  Future<AppResult<void>> call(UpdateOrderStatusCommand command) {
    return guardAppResult(() => _repository.markReady(command.orderId.value));
  }
}

class MarkOrderPreparingUseCase {
  const MarkOrderPreparingUseCase(this._repository);

  final VendorOrdersRepository _repository;

  Future<AppResult<void>> call(UpdateOrderStatusCommand command) {
    return guardAppResult(
      () => _repository.markPreparing(command.orderId.value),
    );
  }
}
