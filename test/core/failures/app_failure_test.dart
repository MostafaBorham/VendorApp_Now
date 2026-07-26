import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/exceptions/vendor_products_exception.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/exceptions/vendor_support_tickets_exception.dart';

void main() {
  group('mapToAppFailure', () {
    test('maps vendor products transport failures to NetworkFailure', () {
      final failure = mapToAppFailure(
        const VendorProductsException.transportFailure('offline'),
      );

      expect(failure, isA<NetworkFailure>());
      expect(failure.message, 'offline');
    });

    test(
      'maps vendor support tickets transport failures to NetworkFailure',
      () {
        final failure = mapToAppFailure(
          const VendorSupportTicketsException.transportFailure('offline'),
        );

        expect(failure, isA<NetworkFailure>());
        expect(failure.message, 'offline');
      },
    );

    test('maps a vendor products 401 exception to UnauthorizedFailure', () {
      final failure = mapToAppFailure(const VendorProductsException(null, 401));

      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.statusCode, 401);
    });

    test(
      'maps a vendor support tickets 401 exception to UnauthorizedFailure',
      () {
        final failure = mapToAppFailure(
          const VendorSupportTicketsException(null, 401),
        );

        expect(failure, isA<UnauthorizedFailure>());
        expect(failure.statusCode, 401);
      },
    );
  });
}
