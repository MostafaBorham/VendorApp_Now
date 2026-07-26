import '../domain/contracts/vendor_orders_repository.dart';
import '../domain/models/order_timeline_entry.dart';
import '../domain/models/vendor_order.dart';
import '../domain/models/vendor_orders_page.dart';

class OrdersService {
  const OrdersService(this._repository);

  final VendorOrdersRepositoryContract _repository;

  Future<List<VendorOrder>> fetchPendingOrders() {
    return _repository.fetchPendingOrders();
  }

  Future<List<VendorOrder>> fetchInProgressOrders() {
    return _repository.fetchInProgressOrders();
  }

  Future<VendorOrdersPage> fetchOrdersLogPage({required int page}) {
    return _repository.fetchOrdersLogPage(page: page);
  }

  Future<VendorOrder?> fetchOrder(String uuid) {
    return _repository.fetchOrder(uuid);
  }

  Future<List<OrderTimelineEntry>> fetchTimeline(String uuid) {
    return _repository.fetchTimeline(uuid);
  }

  Future<void> acceptOrder(String uuid) {
    return _repository.acceptOrder(uuid);
  }

  Future<void> rejectOrder(String uuid, String? reason) {
    return _repository.rejectOrder(uuid, reason);
  }

  Future<void> markReady(String uuid) {
    return _repository.markReady(uuid);
  }
}
