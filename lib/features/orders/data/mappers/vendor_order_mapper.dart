import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';
import 'package:nowdelivery_vendor_app/features/products/data/mappers/vendor_product_payload_mapper.dart';

import '../../domain/entities/vendor_order.dart';

class VendorOrderMapper {
  static VendorOrder fromMap(Map<String, dynamic> json) {
    final rawItems = json['items'];

    return VendorOrder(
      uuid: coerceString(json['uuid']),
      orderNumber: coerceString(json['order_number']),
      status: coerceString(json['status']),
      deliveryAddress: json['delivery_address'] is String
          ? json['delivery_address'] as String
          : null,
      subtotal: _toDouble(json['subtotal']),
      deliveryFee: _toDouble(json['delivery_fee']),
      taxAmount: _toDouble(json['tax_amount']),
      totalAmount: _toDouble(json['total_amount']),
      respondByAt: coerceDateTime(json['respond_by_at']),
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
      productName: coerceString(json['product_name'], fallback: 'Item'),
      quantity: coerceInt(json['quantity']),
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

  static double _toDouble(Object? raw) {
    if (raw is num) return raw.toDouble();
    return double.tryParse('$raw') ?? 0;
  }
}
