import 'vendor_order.dart';

class VendorOrdersPage {
  const VendorOrdersPage({required this.orders, required this.hasMore});

  final List<VendorOrder> orders;
  final bool hasMore;
}
