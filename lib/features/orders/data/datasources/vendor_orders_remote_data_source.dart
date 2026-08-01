import 'dart:convert';

import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_response.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/exceptions/vendor_orders_exception.dart';

class VendorOrdersRemoteDataSource extends VendorApiTransport {
  VendorOrdersRemoteDataSource({super.client});

  static const int maxPerPage = 50;

  Future<VendorApiResponse> fetchOrders({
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

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> fetchOrder({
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

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> fetchTimeline({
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

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> updateStatus({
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

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
