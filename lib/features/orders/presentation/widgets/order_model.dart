/// Lightweight UI model backing a single order card.
///
/// [total] is kept pre-formatted (e.g. `5,043`) so the cards stay free of
/// number-formatting concerns, and [remaining] is only meaningful for new
/// orders, where it drives the confirmation countdown. [items] and [summary]
/// back the order-details screen and are empty/null for the compact cards that
/// do not need them.
class OrderModel {
  const OrderModel({
    this.uuid = '',
    this.status = '',
    required this.orderNumber,
    required this.location,
    required this.total,
    this.remaining = Duration.zero,
    this.items = const [],
    this.summary,
  });

  /// The backend order's UUID, used to call the Accept/Reject endpoints.
  /// Empty for the sample/demo data, which has nothing to call.
  final String uuid;

  /// The backend's raw status string. Empty for the sample/demo data.
  final String status;
  final String orderNumber;
  final String location;
  final String total;
  final Duration remaining;
  final List<OrderLineItem> items;
  final OrderSummary? summary;

  OrderModel copyWith({String? status}) {
    return OrderModel(
      uuid: uuid,
      status: status ?? this.status,
      orderNumber: orderNumber,
      location: location,
      total: total,
      remaining: remaining,
      items: items,
      summary: summary,
    );
  }
}

/// A single product line within an order, as shown on the details screen.
///
/// When [oldPrice] is set the item is discounted: [price] is the (red) current
/// price and [oldPrice] the struck-through original.
class OrderLineItem {
  const OrderLineItem({
    required this.name,
    this.specs = const [],
    this.quantity = 1,
    required this.price,
    this.oldPrice,
    this.isAvailable = false,
  });

  final String name;
  final List<String> specs;
  final int quantity;
  final String price;
  final String? oldPrice;
  final bool isAvailable;
}

/// The cost breakdown shown in the "Order Summary" card.
class OrderSummary {
  const OrderSummary({
    required this.subtotal,
    required this.delivery,
    required this.vat,
    required this.total,
  });

  final String subtotal;
  final String delivery;
  final String vat;
  final String total;
}
