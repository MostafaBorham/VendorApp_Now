import 'dart:convert';

import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/exceptions/vendor_orders_exception.dart';

/// Raw result of a vendor orders API call — status code and decoded body
/// only, with no interpretation applied.
class VendorOrdersApiResponse {
  const VendorOrdersApiResponse({required this.statusCode, required this.body});

  final int statusCode;
  final Map<String, dynamic> body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// Transport layer for the vendor's own orders.
class VendorOrdersRemoteDataSource extends VendorApiTransport {
  VendorOrdersRemoteDataSource({super.client});

  static const int maxPerPage = 50;

  /// Fetches a page of the vendor's orders, filtered by either a single
  /// [status] or several [statuses] at once (e.g. the "In Progress" feed's
  /// accepted+preparing+ready, or the "Orders Log" feed's rejected+picked-up).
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
        if (statuses != null && statuses.isNotEmpty) 'statuses': statuses.join(','),
        'page': '$page',
        'per_page': '$perPage',
      },
    );

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) => throw VendorOrdersException.transportFailure(message),
    );

    return VendorOrdersApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  /// Fetches a single order by uuid — used to silently re-check an order
  /// whose confirmation countdown has expired, without reloading the whole
  /// list.
  Future<VendorOrdersApiResponse> fetchOrder({
    required String token,
    required String uuid,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/orders/${Uri.encodeComponent(uuid)}',
    );

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) => throw VendorOrdersException.transportFailure(message),
    );

    return VendorOrdersApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  /// Fetches an order's status-change history via
  /// `GET /api/v1/vendor/orders/{uuid}/timeline`.
  Future<VendorOrdersApiResponse> fetchTimeline({
    required String token,
    required String uuid,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/orders/${Uri.encodeComponent(uuid)}/timeline',
    );

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) => throw VendorOrdersException.transportFailure(message),
    );

    return VendorOrdersApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  /// Advances or refuses a pending order via
  /// `PUT /api/v1/vendor/orders/{uuid}/status`.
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
      onTransportFailure: (message) => throw VendorOrdersException.transportFailure(message),
    );

    return VendorOrdersApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
