import '../../presentation/widgets/order_model.dart';
import '../models/vendor_order.dart';

/// Maps a fetched [VendorOrder] into the [OrderModel] the existing Orders
/// widgets already render — no widget needs to change shape to consume it.
///
/// Amounts are passed through as plain numbers — [RiyalPrice] formats them at
/// render time, so nothing here needs to know or care about display format.
class VendorOrderMapper {
  static OrderModel toOrderModel(VendorOrder order) {
    final respondByAt = order.respondByAt;

    return OrderModel(
      uuid: order.uuid,
      status: order.status,
      orderNumber: '#${order.orderNumber}',
      location: order.deliveryAddress ?? '',
      total: order.totalAmount,
      // Negative when the deadline already passed by fetch time —
      // OrderCountdown starts directly in its expired/overtime state then.
      // respondByAt (the real absolute deadline) is what OrderCountdown
      // actually anchors to; this relative snapshot is only a fallback for
      // the demo/skeleton data, which has no absolute deadline of its own.
      remaining: respondByAt != null
          ? respondByAt.difference(DateTime.now())
          : Duration.zero,
      respondByAt: respondByAt,
      items: order.items
          .map(
            (item) => OrderLineItem(
              name: item.productName,
              quantity: item.quantity,
              price: item.totalPrice,
              // The line was actually discounted — show what it would have
              // cost without that discount, struck through, beside the real
              // (already-discounted) total above.
              oldPrice: item.discount > 0
                  ? item.totalPrice + item.discount
                  : null,
              imageUrl: item.imageUrl,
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
