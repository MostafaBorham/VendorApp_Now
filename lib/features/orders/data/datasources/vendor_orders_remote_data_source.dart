import 'dart:convert';

import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/exceptions/vendor_orders_exception.dart';

class VendorOrdersApiResponse {
  const VendorOrdersApiResponse({required this.statusCode, required this.body});

  final int statusCode;
  final Map<String, dynamic> body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

class VendorOrdersRemoteDataSource extends VendorApiTransport {
  VendorOrdersRemoteDataSource({super.client});

  static const int maxPerPage = 50;

  Future<VendorOrdersApiResponse> fetchOrders({
    required String token,
    String? status,
    List<String>? statuses,
    required int page,
    int perPage = maxPerPage,
  }) async {
    final uri = BackendApiConfig.buildUri('/api/v1/vendor/orders').replace(
      queryParameters: {
        'status': ?status,
        if (statuses != null && statuses.isNotEmpty)
          'statuses': statuses.join(','),
        'page': '$page',
        'per_page': '$perPage',
      },
    );

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorOrdersException.transportFailure(message),
      retries: 2,
    );

    return VendorOrdersApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorOrdersApiResponse> fetchOrder({
    required String token,
    required String uuid,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/orders/${Uri.encodeComponent(uuid)}',
    );

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorOrdersException.transportFailure(message),
      retries: 2,
    );

    return VendorOrdersApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorOrdersApiResponse> fetchTimeline({
    required String token,
    required String uuid,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/orders/${Uri.encodeComponent(uuid)}/timeline',
    );

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorOrdersException.transportFailure(message),
      retries: 2,
    );

    return VendorOrdersApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorOrdersApiResponse> updateStatus({
    required String token,
    required String uuid,
    required String status,
    String? reason,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/orders/${Uri.encodeComponent(uuid)}/status',
    );

    final response = await send(
      () => client.put(
        uri,
        headers: buildHeaders(token),
        body: jsonEncode({'status': status, 'reason': ?reason}),
      ),
      onTransportFailure: (message) =>
          throw VendorOrdersException.transportFailure(message),
    );

    return VendorOrdersApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
