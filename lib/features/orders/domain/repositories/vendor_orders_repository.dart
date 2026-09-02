import '../entities/order_timeline_entry.dart';
import '../entities/vendor_order.dart';
import '../entities/vendor_orders_page.dart';

abstract interface class VendorOrdersRepository {
  Future<List<VendorOrder>> fetchPendingOrders();
  Future<List<VendorOrder>> fetchInProgressOrders();
  Future<VendorOrdersPage> fetchInProgressOrdersPage({
    required int page,
    int? perPage,
  });
  Future<VendorOrdersPage> fetchOrdersLogPage({required int page});
  Future<VendorOrder?> fetchOrder(String uuid);
  Future<List<OrderTimelineEntry>> fetchTimeline(String uuid);
  Future<void> acceptOrder(String uuid);
  Future<void> rejectOrder(String uuid, String? reason);
  Future<void> markReady(String uuid);
  Future<void> markPreparing(String uuid);
}
