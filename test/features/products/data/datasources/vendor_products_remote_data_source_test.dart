import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/features/products/data/datasources/vendor_products_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/exceptions/vendor_products_exception.dart';

void main() {
  test(
    'fetchProducts retries GET transport failures twice before failing',
    () async {
      var attempts = 0;
      final dataSource = VendorProductsRemoteDataSource(
        client: MockClient((request) async {
          attempts++;
          throw http.ClientException('offline');
        }),
      );

      await expectLater(
        dataSource.fetchProducts(token: 'vendor-token', page: 1),
        throwsA(
          isA<VendorProductsException>().having(
            (error) => error.isNetworkFailure,
            'isNetworkFailure',
            true,
          ),
        ),
      );

      expect(attempts, 3);
    },
  );
}
