import 'package:nowdelivery_vendor_app/features/products/data/mappers/vendor_product_payload_mapper.dart';

import '../../domain/models/vendor_order.dart';

class VendorOrderMapper {
  static VendorOrder fromMap(Map<String, dynamic> json) {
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
          ? rawItems.whereType<Map<String, dynamic>>().map(itemFromMap).toList()
          : const [],
    );
  }

  static VendorOrderItem itemFromMap(Map<String, dynamic> json) {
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
      product: product is Map<String, dynamic>
          ? VendorProductPayloadMapper.fromMap(product)
          : null,
    );
  }

  static int _toInt(Object? raw) {
    if (raw is int) return raw;
    return int.tryParse('$raw') ?? 0;
  }

  static double _toDouble(Object? raw) {
    if (raw is num) return raw.toDouble();
    return double.tryParse('$raw') ?? 0;
  }

  static DateTime? _toDateTime(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}
