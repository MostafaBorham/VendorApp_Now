import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/datasources/vendor_support_tickets_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/exceptions/vendor_support_tickets_exception.dart';

void main() {
  group('VendorSupportTicketsRemoteDataSource GET retries', () {
    test('list retries transport failures twice before failing', () async {
      var attempts = 0;
      final dataSource = VendorSupportTicketsRemoteDataSource(
        client: MockClient((request) async {
          attempts++;
          throw http.ClientException('offline');
        }),
      );

      await expectLater(
        dataSource.list(token: 'vendor-token'),
        throwsA(
          isA<VendorSupportTicketsException>().having(
            (error) => error.isNetworkFailure,
            'isNetworkFailure',
            true,
          ),
        ),
      );

      expect(attempts, 3);
    });

    test('show retries transport failures twice before failing', () async {
      var attempts = 0;
      final dataSource = VendorSupportTicketsRemoteDataSource(
        client: MockClient((request) async {
          attempts++;
          throw http.ClientException('offline');
        }),
      );

      await expectLater(
        dataSource.show(token: 'vendor-token', ticketId: 1),
        throwsA(
          isA<VendorSupportTicketsException>().having(
            (error) => error.isNetworkFailure,
            'isNetworkFailure',
            true,
          ),
        ),
      );

      expect(attempts, 3);
    });

    test('download retries transport failures twice before failing', () async {
      var attempts = 0;
      final dataSource = VendorSupportTicketsRemoteDataSource(
        client: MockClient((request) async {
          attempts++;
          throw http.ClientException('offline');
        }),
      );

      await expectLater(
        dataSource.download(
          token: 'vendor-token',
          url:
              'https://www.now-delivery.com/api/v1/vendor/support-tickets/1/attachments/2/download',
        ),
        throwsA(
          isA<VendorSupportTicketsException>().having(
            (error) => error.isNetworkFailure,
            'isNetworkFailure',
            true,
          ),
        ),
      );

      expect(attempts, 3);
    });
  });
}
