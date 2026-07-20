import 'dart:convert';

import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/exceptions/vendor_products_exception.dart';

/// Raw result of a vendor products API call — status code and decoded body
/// only, with no interpretation applied.
class VendorProductsApiResponse {
  const VendorProductsApiResponse({required this.statusCode, required this.body});

  final int statusCode;
  final Map<String, dynamic> body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// Transport layer for the vendor's own product catalogue.
class VendorProductsRemoteDataSource extends VendorApiTransport {
  VendorProductsRemoteDataSource({super.client});

  static const int maxPerPage = 100;

  Future<VendorProductsApiResponse> fetchProducts({
    required String token,
    required int page,
    int perPage = maxPerPage,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/products',
    ).replace(queryParameters: {'page': '$page', 'per_page': '$perPage'});

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) => throw VendorProductsException(message),
    );

    return VendorProductsApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  /// Flips the product's publish lifecycle between `published` and `draft`
  /// — the same action the vendor web dashboard's Active/Inactive switch
  /// performs, via `PATCH /api/v1/vendor/products/{slug}/status`.
  Future<VendorProductsApiResponse> setStatus({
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
      onTransportFailure: (message) => throw VendorProductsException(message),
    );

    return VendorProductsApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
