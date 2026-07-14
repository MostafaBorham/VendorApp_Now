import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';

void main() {
  group('SessionExpiryBus', () {
    test('notifyExpired increments the tick count', () {
      final before = SessionExpiryBus.ticks.value;

      SessionExpiryBus.notifyExpired();

      expect(SessionExpiryBus.ticks.value, before + 1);
    });

    test('every call notifies registered listeners', () {
      var notifications = 0;
      void listener() => notifications++;

      SessionExpiryBus.ticks.addListener(listener);
      addTearDown(() => SessionExpiryBus.ticks.removeListener(listener));

      SessionExpiryBus.notifyExpired();
      SessionExpiryBus.notifyExpired();

      expect(notifications, 2);
    });
  });
}
