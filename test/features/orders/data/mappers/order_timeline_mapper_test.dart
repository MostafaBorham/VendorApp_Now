import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/order_timeline_mapper.dart';

void main() {
  group('OrderTimelineMapper.fromMap', () {
    test('parses status and timestamp', () {
      final entry = OrderTimelineMapper.fromMap({
        'status': 'accepted',
        'createdAt': '2026-01-01T10:00:00+00:00',
      });

      expect(entry.status, 'accepted');
      expect(entry.occurredAt, isNotNull);
    });

    test('falls back safely when the payload is malformed', () {
      final entry = OrderTimelineMapper.fromMap(const {});

      expect(entry.status, '');
      expect(entry.occurredAt, isNull);
    });
  });
}
