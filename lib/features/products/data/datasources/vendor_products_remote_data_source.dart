import 'dart:convert';

import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_response.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/exceptions/vendor_products_exception.dart';

class VendorProductsRemoteDataSource extends VendorApiTransport {
  VendorProductsRemoteDataSource({super.client});

  static const int maxPerPage = 100;

  Future<VendorApiResponse> fetchProducts({
    required String token,
    required int page,
    int perPage = maxPerPage,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/products',
    ).replace(queryParameters: {'page': '$page', 'per_page': '$perPage'});

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorProductsException.transportFailure(message),
      retries: 2,
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> setStatus({
    required String token,
    required String slug,
    required int lockVersion,
    required String status,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/products/${Uri.encodeComponent(slug)}/status',
    );

    final response = await send(
      () => client.patch(
        uri,
        headers: buildHeaders(token),
        body: jsonEncode({'lock_version': lockVersion, 'status': status}),
      ),
      onTransportFailure: (message) =>
          throw VendorProductsException.transportFailure(message),
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
