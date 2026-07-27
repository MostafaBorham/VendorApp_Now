import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/exceptions/vendor_complaints_exception.dart';

void main() {
  group('VendorComplaintsException.kind', () {
    test('a real transport failure classifies as network', () {
      const error = VendorComplaintsException.transportFailure(
        'Connection failed',
      );

      expect(error.kind, VendorComplaintsFailureKind.network);
      expect(error.isNetworkFailure, isTrue);
    });

    test(
      'the bare generic fallback (no status, not a transport failure) is unknown, not network',
      () {
        const error = VendorComplaintsException();

        expect(error.kind, VendorComplaintsFailureKind.unknown);
        expect(error.isNetworkFailure, isFalse);
      },
    );

    test('422 classifies as validation', () {
      const error = VendorComplaintsException(
        'The email field is invalid.',
        422,
      );

      expect(error.kind, VendorComplaintsFailureKind.validation);
      expect(error.isValidationFailure, isTrue);
    });

    test('5xx classifies as server', () {
      expect(
        const VendorComplaintsException('boom', 500).kind,
        VendorComplaintsFailureKind.server,
      );
      expect(
        const VendorComplaintsException('boom', 503).kind,
        VendorComplaintsFailureKind.server,
      );
    });

    test('an unmapped status classifies as unknown', () {
      const error = VendorComplaintsException('teapot', 418);

      expect(error.kind, VendorComplaintsFailureKind.unknown);
    });
  });

  group('VendorComplaintsException.hasMessage', () {
    test('true when a non-empty message is set', () {
      expect(const VendorComplaintsException('boom').hasMessage, isTrue);
    });

    test('false when message is null or blank', () {
      expect(const VendorComplaintsException().hasMessage, isFalse);
      expect(const VendorComplaintsException('   ').hasMessage, isFalse);
    });
  });
}
