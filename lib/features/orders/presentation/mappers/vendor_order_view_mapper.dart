import 'package:clock/clock.dart';

import '../../domain/entities/vendor_order.dart';
import '../widgets/order_model.dart';

class VendorOrderViewMapper {
  static OrderModel toOrderModel(VendorOrder order) {
    final respondByAt = order.respondByAt;

    return OrderModel(
      uuid: order.uuid,
      status: order.status,
      orderNumber: '#${order.orderNumber}',
      location: order.deliveryAddress ?? '',
      total: order.totalAmount,
      remaining: respondByAt != null
          ? respondByAt.difference(clock.now())
          : Duration.zero,
      respondByAt: respondByAt,
      items: order.items
          .map(
            (item) => OrderLineItem(
              name: item.productName,
              quantity: item.quantity,
              price: item.totalPrice,
              oldPrice: item.discount > 0
                  ? item.totalPrice + item.discount
                  : null,
              imageUrl: item.imageUrl,
              product: item.product,
            ),
          )
          .toList(),
      summary: OrderSummary(
        subtotal: order.subtotal,
        delivery: order.deliveryFee,
        vat: order.taxAmount,
        total: order.totalAmount,
      ),
    );
  }
}
