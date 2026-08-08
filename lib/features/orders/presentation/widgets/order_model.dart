import 'package:nowdelivery_vendor_app/features/products/domain/entities/vendor_product.dart';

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

  final String uuid;

  final String status;
  final String orderNumber;
  final String location;
  final double total;
  final Duration remaining;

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

class OrderLineItem {
  const OrderLineItem({
    required this.name,
    this.specs = const [],
    this.quantity = 1,
    required this.price,
    this.oldPrice,
    this.imageUrl,
    this.product,
  });

  final String name;
  final List<String> specs;
  final int quantity;
  final double price;
  final double? oldPrice;
  final String? imageUrl;
  final VendorProduct? product;
}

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
