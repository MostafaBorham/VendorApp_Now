import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';

void main() {
  group('VendorOrderMapper.fromMap', () {
    test('maps top-level order fields and item collections', () {
      final order = VendorOrderMapper.fromMap({
        'uuid': 'abc-123',
        'order_number': '1042',
        'status': 'accepted',
        'delivery_address': 'Riyadh',
        'subtotal': 5028,
        'delivery_fee': 15,
        'tax_amount': 655.83,
        'total_amount': 5043,
        'respond_by_at': '2026-07-20T10:00:00+00:00',
        'items': [
          {
            'product_name': 'Widget',
            'quantity': 2,
            'unit_price': 50,
            'total_price': 100,
            'discount': 10,
            'product': {
              'primary_image': {
                'download_url': 'https://cdn.example.com/widget.png',
              },
            },
          },
        ],
      });

      expect(order.uuid, 'abc-123');
      expect(order.orderNumber, '1042');
      expect(order.status, 'accepted');
      expect(order.deliveryAddress, 'Riyadh');
      expect(order.subtotal, 5028);
      expect(order.deliveryFee, 15);
      expect(order.taxAmount, 655.83);
      expect(order.totalAmount, 5043);
      expect(order.respondByAt, isNotNull);
      expect(order.items, hasLength(1));
      expect(order.items.single.productName, 'Widget');
      expect(order.items.single.quantity, 2);
      expect(order.items.single.unitPrice, 50);
      expect(order.items.single.totalPrice, 100);
      expect(order.items.single.discount, 10);
      expect(order.items.single.imageUrl, 'https://cdn.example.com/widget.png');
    });

    test('carries the embedded product so availability can be toggled', () {
      final order = VendorOrderMapper.fromMap({
        'uuid': 'abc-123',
        'items': [
          {
            'product_name': 'Widget',
            'product': {
              'id': 7,
              'slug': 'widget',
              'lock_version': 3,
              'status': 'published',
            },
          },
          {'product_name': 'Deleted product'},
        ],
      });

      final product = order.items.first.product;
      expect(product?.slug, 'widget');
      expect(product?.lockVersion, 3);
      expect(product?.status, 'published');
      expect(order.items.last.product, isNull);
    });

    test('uses safe defaults for malformed payloads', () {
      final order = VendorOrderMapper.fromMap(const {});

      expect(order.uuid, '');
      expect(order.orderNumber, '');
      expect(order.status, '');
      expect(order.deliveryAddress, isNull);
      expect(order.subtotal, 0);
      expect(order.items, isEmpty);
    });
  });
}
