import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/models/vendor_order.dart';

void main() {
  group('VendorOrderMapper.toOrderModel', () {
    test('maps identity fields, passes amounts through as plain numbers, and prefixes the order number', () {
      final order = VendorOrder(
        uuid: 'abc-123',
        orderNumber: '1042',
        status: 'accepted',
        deliveryAddress: 'Riyadh',
        subtotal: 5028,
        deliveryFee: 15,
        taxAmount: 655.83,
        totalAmount: 5043,
        respondByAt: null,
        items: const [
          VendorOrderItem(productName: 'Widget', quantity: 2, unitPrice: 50, totalPrice: 100),
        ],
      );

      final model = VendorOrderMapper.toOrderModel(order);

      expect(model.uuid, 'abc-123');
      expect(model.status, 'accepted');
      expect(model.orderNumber, '#1042');
      expect(model.location, 'Riyadh');
      expect(model.total, 5043);
      expect(model.summary?.subtotal, 5028);
      expect(model.summary?.delivery, 15);
      expect(model.summary?.vat, 655.83);
      expect(model.items.single.name, 'Widget');
      expect(model.items.single.quantity, 2);
      expect(model.items.single.price, 100);
    });

    test('a discounted item gets oldPrice = totalPrice + discount', () {
      final order = VendorOrder(
        uuid: 'x',
        orderNumber: '1',
        status: 'pending',
        deliveryAddress: null,
        subtotal: 0,
        deliveryFee: 0,
        taxAmount: 0,
        totalAmount: 0,
        respondByAt: null,
        items: const [
          VendorOrderItem(
            productName: 'Widget',
            quantity: 1,
            unitPrice: 80,
            totalPrice: 80,
            discount: 20,
            imageUrl: 'https://cdn.example.com/widget.png',
          ),
        ],
      );

      final item = VendorOrderMapper.toOrderModel(order).items.single;

      expect(item.price, 80);
      expect(item.oldPrice, 100);
      expect(item.imageUrl, 'https://cdn.example.com/widget.png');
    });

    test('an undiscounted item has no oldPrice', () {
      final order = VendorOrder(
        uuid: 'x',
        orderNumber: '1',
        status: 'pending',
        deliveryAddress: null,
        subtotal: 0,
        deliveryFee: 0,
        taxAmount: 0,
        totalAmount: 0,
        respondByAt: null,
        items: const [
          VendorOrderItem(productName: 'Widget', quantity: 1, unitPrice: 80, totalPrice: 80),
        ],
      );

      final item = VendorOrderMapper.toOrderModel(order).items.single;

      expect(item.oldPrice, isNull);
      expect(item.imageUrl, isNull);
    });

    test('remaining is Duration.zero when there is no response deadline', () {
      final order = VendorOrder(
        uuid: 'x',
        orderNumber: '1',
        status: 'pending',
        deliveryAddress: null,
        subtotal: 0,
        deliveryFee: 0,
        taxAmount: 0,
        totalAmount: 0,
        respondByAt: null,
        items: const [],
      );

      final model = VendorOrderMapper.toOrderModel(order);

      expect(model.remaining, Duration.zero);
    });

    test('remaining is positive when the deadline is still in the future', () {
      final order = VendorOrder(
        uuid: 'x',
        orderNumber: '1',
        status: 'pending',
        deliveryAddress: null,
        subtotal: 0,
        deliveryFee: 0,
        taxAmount: 0,
        totalAmount: 0,
        respondByAt: DateTime.now().add(const Duration(seconds: 30)),
        items: const [],
      );

      final model = VendorOrderMapper.toOrderModel(order);

      expect(model.remaining.isNegative, isFalse);
      expect(model.remaining.inSeconds, greaterThan(20));
    });

    test('remaining is negative when the deadline already passed', () {
      final order = VendorOrder(
        uuid: 'x',
        orderNumber: '1',
        status: 'pending',
        deliveryAddress: null,
        subtotal: 0,
        deliveryFee: 0,
        taxAmount: 0,
        totalAmount: 0,
        respondByAt: DateTime.now().subtract(const Duration(seconds: 10)),
        items: const [],
      );

      final model = VendorOrderMapper.toOrderModel(order);

      expect(model.remaining.isNegative, isTrue);
    });
  });
}
