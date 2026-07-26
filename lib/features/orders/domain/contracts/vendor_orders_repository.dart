import '../models/order_timeline_entry.dart';
import '../models/vendor_order.dart';
import '../models/vendor_orders_page.dart';

abstract interface class VendorOrdersRepositoryContract {
  Future<List<VendorOrder>> fetchPendingOrders();
  Future<List<VendorOrder>> fetchInProgressOrders();
  Future<VendorOrdersPage> fetchOrdersLogPage({required int page});
  Future<VendorOrder?> fetchOrder(String uuid);
  Future<List<OrderTimelineEntry>> fetchTimeline(String uuid);
  Future<void> acceptOrder(String uuid);
  Future<void> rejectOrder(String uuid, String? reason);
  Future<void> markReady(String uuid);
}
