import 'vendor_order.dart';

class VendorOrdersPage {
  const VendorOrdersPage({
    required this.orders,
    required this.hasMore,
    this.lastPage,
    this.total,
  });

  final List<VendorOrder> orders;
  final bool hasMore;

  /// The total number of pages the backend reports for this feed, when known.
  /// Used to fan out the remaining pages concurrently instead of walking them
  /// one round-trip at a time.
  final int? lastPage;

  /// The total number of items across all pages, when the backend reports it.
  /// Lets a paginated list show an accurate count from the first page without
  /// having to fetch every page.
  final int? total;
}
