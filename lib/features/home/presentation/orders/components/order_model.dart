/// Lightweight UI model backing a single order card.
///
/// [total] is kept pre-formatted (e.g. `5,043`) so the cards stay free of
/// number-formatting concerns, and [remaining] is only meaningful for new
/// orders, where it drives the confirmation countdown. [items] and [summary]
/// back the order-details screen and are empty/null for the compact cards that
/// do not need them.
class OrderModel {
  const OrderModel({
    required this.orderNumber,
    required this.location,
    required this.total,
    this.remaining = Duration.zero,
    this.items = const [],
    this.summary,
  });

  final String orderNumber;
  final String location;
  final String total;
  final Duration remaining;
  final List<OrderLineItem> items;
  final OrderSummary? summary;
}

/// A single product line within an order, as shown on the details screen.
///
/// When [oldPrice] is set the item is discounted: [price] is the (red) current
/// price and [oldPrice] the struck-through original.
class OrderLineItem {
  const OrderLineItem({
    required this.name,
    this.specs = const [],
    this.quantity = 1,
    required this.price,
    this.oldPrice,
    this.isAvailable = false,
  });

  final String name;
  final List<String> specs;
  final int quantity;
  final String price;
  final String? oldPrice;
  final bool isAvailable;
}

/// The cost breakdown shown in the "Order Summary" card.
class OrderSummary {
  const OrderSummary({
    required this.subtotal,
    required this.delivery,
    required this.vat,
    required this.total,
  });

  final String subtotal;
  final String delivery;
  final String vat;
  final String total;
}

/// Sample data — replaced by real orders once the data layer lands.
const String _sampleLocation = 'Saudi Arabia, Riyadh, District Four';

const List<OrderModel> sampleNewOrders = [
  OrderModel(
    orderNumber: '#544658468',
    location: _sampleLocation,
    total: '5,043',
    remaining: Duration(seconds: 42),
    items: [
      OrderLineItem(
        name: 'Huawei MateBook D 16, Core I5, 16GB, 512GB, 16 Inches, Silver',
        specs: ['Number Of USB Ports: 3', 'Processor Speed: Up To 4.4GHz'],
        price: '329',
        oldPrice: '699',
        isAvailable: false,
      ),
      OrderLineItem(
        name:
            'Apple IPhone 15 Pro Max, 5th Generation, 6.7 Inches, 1TB, '
            'Natural Titanium',
        specs: [
          'Screen Size (Inches): 6.7 Inches',
          'Internal Memory: 1TB',
          'Version: International Version (ESIM)',
        ],
        price: '4,699',
        isAvailable: true,
      ),
    ],
    summary: OrderSummary(
      subtotal: '5,028',
      delivery: '15.00',
      vat: '655.83',
      total: '5,043',
    ),
  ),
  OrderModel(
    orderNumber: '#544658312',
    location: _sampleLocation,
    total: '812',
    remaining: Duration(minutes: 1, seconds: 15),
    items: [
      OrderLineItem(
        name: 'Apple AirPods Pro (2nd Generation), USB-C, White',
        specs: ['Connectivity: Bluetooth 5.3', 'Noise Cancellation: Active'],
        price: '812',
        isAvailable: true,
      ),
    ],
    summary: OrderSummary(
      subtotal: '797',
      delivery: '15.00',
      vat: '0.00',
      total: '812',
    ),
  ),
];
