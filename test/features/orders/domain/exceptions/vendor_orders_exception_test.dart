import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';

void main() {
  group('VendorOrdersException.kind', () {
    test('a real transport failure classifies as network', () {
      const error = VendorOrdersException.transportFailure('Connection failed');

      expect(error.kind, VendorOrdersFailureKind.network);
      expect(error.isNetworkFailure, isTrue);
    });

    test(
      'the bare generic fallback (no status, not a transport failure) is unknown, not network',
      () {
        const error = VendorOrdersException();

        expect(error.kind, VendorOrdersFailureKind.unknown);
        expect(error.isNetworkFailure, isFalse);
      },
    );

    test('401 classifies as unauthenticated', () {
      const error = VendorOrdersException('Unauthenticated.', 401);

      expect(error.kind, VendorOrdersFailureKind.unauthenticated);
    });

    test('400 and 422 classify as validation', () {
      expect(
        const VendorOrdersException('bad', 400).kind,
        VendorOrdersFailureKind.validation,
      );
      expect(
        const VendorOrdersException('bad', 422).kind,
        VendorOrdersFailureKind.validation,
      );
    });

    test('5xx classifies as server', () {
      expect(
        const VendorOrdersException('boom', 500).kind,
        VendorOrdersFailureKind.server,
      );
      expect(
        const VendorOrdersException('boom', 503).kind,
        VendorOrdersFailureKind.server,
      );
    });

    test('an unmapped status classifies as unknown', () {
      const error = VendorOrdersException('teapot', 418);

      expect(error.kind, VendorOrdersFailureKind.unknown);
    });
  });
}
