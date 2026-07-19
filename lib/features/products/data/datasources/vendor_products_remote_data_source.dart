import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';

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
class VendorProductsRemoteDataSource {
  VendorProductsRemoteDataSource({http.Client? client})
    : _client = client ?? http.Client();

  static const int maxPerPage = 100;
  static const Duration _requestTimeout = Duration(seconds: 15);

  final http.Client _client;

  Future<VendorProductsApiResponse> fetchProducts({
    required String token,
    required int page,
    int perPage = maxPerPage,
  }) {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/products',
    ).replace(queryParameters: {'page': '$page', 'per_page': '$perPage'});

    return _send(() => _client.get(uri, headers: _headers(token)));
  }

  /// Flips the product's publish lifecycle between `published` and `draft`
  /// — the same action the vendor web dashboard's Active/Inactive switch
  /// performs, via `PATCH /api/v1/vendor/products/{slug}/status`.
  Future<VendorProductsApiResponse> setStatus({
    required String token,
    required String slug,
    required int lockVersion,
    required String status,
  }) {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/products/${Uri.encodeComponent(slug)}/status',
    );

    return _send(
      () => _client.patch(
        uri,
        headers: _headers(token),
        body: jsonEncode({'lock_version': lockVersion, 'status': status}),
      ),
    );
  }

  void dispose() => _client.close();

  Map<String, String> _headers(String token) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<VendorProductsApiResponse> _send(
    Future<http.Response> Function() request,
  ) async {
    late final http.Response response;

    try {
      response = await request().timeout(_requestTimeout);
    } on http.ClientException catch (error) {
      throw VendorProductsException(error.message);
    } on TimeoutException {
      throw const VendorProductsException();
    } catch (_) {
      throw const VendorProductsException();
    }

    return VendorProductsApiResponse(
      statusCode: response.statusCode,
      body: _decodeBody(response.body),
    );
  }

  Map<String, dynamic> _decodeBody(String body) {
    if (body.trim().isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } on FormatException {
      return <String, dynamic>{};
    }
  }
}
