/// Lightweight UI model backing a single order card.
///
/// [total] is a plain SAR amount — formatting (thousands separators, the
/// riyal glyph) is [RiyalPrice]'s job at render time, not baked in here, so
/// the figure stays usable for anything else that might need it (sorting,
/// summing, a future locale switch). [remaining] is only meaningful for new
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
    this.respondByAt,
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
  final double total;
  final Duration remaining;

  /// The order's real, absolute response deadline — see
  /// [OrderCountdown.deadline] on why this, not just [remaining], is what it
  /// anchors its shown value to. Null for the sample/demo data, which has no
  /// real deadline to anchor to.
  final DateTime? respondByAt;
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
      respondByAt: respondByAt,
      items: items,
      summary: summary,
    );
  }
}

/// A single product line within an order, as shown on the details screen.
///
/// When [oldPrice] is set the item is discounted: [price] is the (red) current
/// price and [oldPrice] the struck-through original. Both are plain SAR
/// amounts — see [OrderModel.total] on why formatting isn't baked in here.
class OrderLineItem {
  const OrderLineItem({
    required this.name,
    this.specs = const [],
    this.quantity = 1,
    required this.price,
    this.oldPrice,
    this.imageUrl,
  });

  final String name;
  final List<String> specs;
  final int quantity;
  final double price;
  final double? oldPrice;

  /// The product's primary image URL — null falls back to the placeholder
  /// icon (the product has no image, or was deleted since the order shipped).
  final String? imageUrl;
}

/// The cost breakdown shown in the "Order Summary" card. Plain SAR amounts —
/// see [OrderModel.total] on why formatting isn't baked in here.
class OrderSummary {
  const OrderSummary({
    required this.subtotal,
    required this.delivery,
    required this.vat,
    required this.total,
  });

  final double subtotal;
  final double delivery;
  final double vat;
  final double total;
}
