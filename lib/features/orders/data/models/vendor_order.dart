/// A single line item within a [VendorOrder], as returned by the nested
/// `OrderItemResource` under `data.orders[].items`.
class VendorOrderItem {
  const VendorOrderItem({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.discount = 0,
    this.imageUrl,
  });

  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  /// The monetary amount discounted off this line's total (e.g. an active
  /// deal at the time the order was placed) — 0 when nothing was discounted.
  final double discount;

  /// The product's primary image, from the nested `product.primary_image`
  /// object — null when the product has no approved primary image, or has
  /// since been deleted (the backend still returns the item's own snapshot
  /// fields above regardless).
  final String? imageUrl;

  factory VendorOrderItem.fromJson(Map<String, dynamic> json) {
    final product = json['product'];
    final primaryImage = product is Map<String, dynamic>
        ? product['primary_image']
        : null;
    final downloadUrl = primaryImage is Map<String, dynamic>
        ? primaryImage['download_url']
        : null;

    return VendorOrderItem(
      productName: json['product_name'] is String
          ? json['product_name'] as String
          : 'Item',
      quantity: _toInt(json['quantity']),
      unitPrice: _toDouble(json['unit_price']),
      totalPrice: _toDouble(json['total_price']),
      discount: _toDouble(json['discount']),
      imageUrl: downloadUrl is String && downloadUrl.isNotEmpty
          ? downloadUrl
          : null,
    );
  }
}

/// A single row of the vendor's own orders, as returned by
/// `GET /api/v1/vendor/orders` (an `OrderResource`). Only the fields the
/// Orders screen actually needs are kept.
class VendorOrder {
  const VendorOrder({
    required this.uuid,
    required this.orderNumber,
    required this.status,
    required this.deliveryAddress,
    required this.subtotal,
    required this.deliveryFee,
    required this.taxAmount,
    required this.totalAmount,
    required this.respondByAt,
    required this.items,
  });

  final String uuid;
  final String orderNumber;

  /// The backend's raw status string (`pending`, `accepted`, `preparing`,
  /// `ready`, `on_the_way`, `delivered`, `cancelled`, `rejected`).
  final String status;
  final String? deliveryAddress;
  final double subtotal;
  final double deliveryFee;
  final double taxAmount;
  final double totalAmount;

  /// The deadline by which the vendor must Accept/Reject this order, from
  /// the backend's `order_response_timeout_seconds` vendor setting. Null
  /// when the order predates that field.
  final DateTime? respondByAt;

  final List<VendorOrderItem> items;

  factory VendorOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];

    return VendorOrder(
      uuid: json['uuid'] is String ? json['uuid'] as String : '',
      orderNumber: json['order_number'] is String
          ? json['order_number'] as String
          : '',
      status: json['status'] is String ? json['status'] as String : '',
      deliveryAddress: json['delivery_address'] is String
          ? json['delivery_address'] as String
          : null,
      subtotal: _toDouble(json['subtotal']),
      deliveryFee: _toDouble(json['delivery_fee']),
      taxAmount: _toDouble(json['tax_amount']),
      totalAmount: _toDouble(json['total_amount']),
      respondByAt: _toDateTime(json['respond_by_at']),
      items: rawItems is List
          ? rawItems
                .whereType<Map<String, dynamic>>()
                .map(VendorOrderItem.fromJson)
                .toList()
          : const [],
    );
  }
}

int _toInt(Object? raw) {
  if (raw is int) return raw;
  return int.tryParse('$raw') ?? 0;
}

double _toDouble(Object? raw) {
  if (raw is num) return raw.toDouble();
  return double.tryParse('$raw') ?? 0;
}

DateTime? _toDateTime(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}
