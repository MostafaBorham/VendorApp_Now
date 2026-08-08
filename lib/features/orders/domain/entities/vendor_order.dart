import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/entities/vendor_product.dart';

class VendorOrderItem {
  const VendorOrderItem({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.discount = 0,
    this.imageUrl,
    this.product,
  });

  final String productName;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final double discount;
  final String? imageUrl;

  /// The catalogue product behind this line, when the order payload embeds it.
  /// Null for deleted products — availability cannot be toggled then.
  final VendorProduct? product;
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

  OrderId get orderId => OrderId.parse(uuid);
}
