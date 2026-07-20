import 'package:intl/intl.dart';

import '../../presentation/widgets/order_model.dart';
import '../models/vendor_order.dart';

/// Maps a fetched [VendorOrder] into the [OrderModel] the existing Orders
/// widgets already render — no widget needs to change shape to consume it.
class VendorOrderMapper {
  static final NumberFormat _amount = NumberFormat('#,##0.##');

  static OrderModel toOrderModel(VendorOrder order) {
    final respondByAt = order.respondByAt;

    return OrderModel(
      uuid: order.uuid,
      status: order.status,
      orderNumber: '#${order.orderNumber}',
      location: order.deliveryAddress ?? '',
      total: _amount.format(order.totalAmount),
      // Negative when the deadline already passed by fetch time —
      // OrderCountdown starts directly in its expired/overtime state then.
      remaining: respondByAt != null
          ? respondByAt.difference(DateTime.now())
          : Duration.zero,
      items: order.items
          .map(
            (item) => OrderLineItem(
              name: item.productName,
              quantity: item.quantity,
              price: _amount.format(item.totalPrice),
            ),
          )
          .toList(),
      summary: OrderSummary(
        subtotal: _amount.format(order.subtotal),
        delivery: _amount.format(order.deliveryFee),
        vat: _amount.format(order.taxAmount),
        total: _amount.format(order.totalAmount),
      ),
    );
  }
}
