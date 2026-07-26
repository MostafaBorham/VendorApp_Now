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

  final double discount;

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

  final String status;
  final String? deliveryAddress;
  final double subtotal;
  final double deliveryFee;
  final double taxAmount;
  final double totalAmount;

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
