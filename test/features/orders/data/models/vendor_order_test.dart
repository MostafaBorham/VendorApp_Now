import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';

void main() {
  group('VendorOrderMapper.fromMap', () {
    test(
      'parses uuid, order_number, status, address, amounts, deadline and items',
      () {
        final order = VendorOrderMapper.fromMap({
          'uuid': 'abc-123',
          'order_number': 'ORD-1',
          'status': 'pending',
          'delivery_address': 'Riyadh, District Four',
          'subtotal': 100.5,
          'delivery_fee': 15,
          'tax_amount': 7.5,
          'total_amount': 123,
          'respond_by_at': '2026-07-20T10:00:00+00:00',
          'items': [
            {
              'product_name': 'Widget',
              'quantity': 2,
              'unit_price': 50,
              'total_price': 100,
            },
          ],
        });

        expect(order.uuid, 'abc-123');
        expect(order.orderNumber, 'ORD-1');
        expect(order.status, 'pending');
        expect(order.deliveryAddress, 'Riyadh, District Four');
        expect(order.subtotal, 100.5);
        expect(order.deliveryFee, 15);
        expect(order.taxAmount, 7.5);
        expect(order.totalAmount, 123);
        expect(order.respondByAt, isNotNull);
        expect(order.items, hasLength(1));
        expect(order.items.single.productName, 'Widget');
        expect(order.items.single.quantity, 2);
        expect(order.items.single.unitPrice, 50);
        expect(order.items.single.totalPrice, 100);
      },
    );

    test('respondByAt is null when the field is missing', () {
      final order = VendorOrderMapper.fromMap({
        'uuid': 'no-deadline',
        'order_number': 'ORD-2',
        'status': 'pending',
      });

      expect(order.respondByAt, isNull);
    });

    test('respondByAt is null for an empty/malformed string', () {
      final order = VendorOrderMapper.fromMap({
        'uuid': 'bad-deadline',
        'order_number': 'ORD-3',
        'status': 'pending',
        'respond_by_at': 'not-a-date',
      });

      expect(order.respondByAt, isNull);
    });

    test('falls back to safe defaults for missing/malformed fields', () {
      final order = VendorOrderMapper.fromMap(const {});

      expect(order.uuid, '');
      expect(order.orderNumber, '');
      expect(order.status, '');
      expect(order.deliveryAddress, isNull);
      expect(order.subtotal, 0);
      expect(order.deliveryFee, 0);
      expect(order.taxAmount, 0);
      expect(order.totalAmount, 0);
      expect(order.items, isEmpty);
    });

    test(
      'a malformed item entry falls back to defaults instead of throwing',
      () {
        final order = VendorOrderMapper.fromMap({
          'uuid': 'x',
          'order_number': 'ORD-4',
          'status': 'pending',
          'items': [
            {
              'quantity': 'not-a-number',
              'unit_price': null,
              'total_price': 'nope',
            },
          ],
        });

        final item = order.items.single;
        expect(item.productName, 'Item');
        expect(item.quantity, 0);
        expect(item.unitPrice, 0);
        expect(item.totalPrice, 0);
        expect(item.discount, 0);
        expect(item.imageUrl, isNull);
      },
    );

    test(
      'an item carries its discount and the product\'s primary image URL',
      () {
        final order = VendorOrderMapper.fromMap({
          'uuid': 'x',
          'order_number': 'ORD-5',
          'status': 'pending',
          'items': [
            {
              'product_name': 'Widget',
              'quantity': 1,
              'unit_price': 80,
              'total_price': 80,
              'discount': 20,
              'product': {
                'primary_image': {
                  'download_url': 'https://cdn.example.com/widget.png',
                },
              },
            },
          ],
        });

        final item = order.items.single;
        expect(item.discount, 20);
        expect(item.imageUrl, 'https://cdn.example.com/widget.png');
      },
    );

    test('imageUrl is null when the product has no primary image', () {
      final order = VendorOrderMapper.fromMap({
        'uuid': 'x',
        'order_number': 'ORD-6',
        'status': 'pending',
        'items': [
          {
            'product_name': 'Widget',
            'quantity': 1,
            'unit_price': 80,
            'total_price': 80,
            'product': {'primary_image': null},
          },
        ],
      });

      expect(order.items.single.imageUrl, isNull);
    });

    test(
      'imageUrl is null when the item has no product at all (deleted product)',
      () {
        final order = VendorOrderMapper.fromMap({
          'uuid': 'x',
          'order_number': 'ORD-7',
          'status': 'pending',
          'items': [
            {
              'product_name': 'Widget',
              'quantity': 1,
              'unit_price': 80,
              'total_price': 80,
            },
          ],
        });

        expect(order.items.single.imageUrl, isNull);
      },
    );
  });
}
