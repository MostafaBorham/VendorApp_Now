import 'dart:convert';

import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/exceptions/vendor_support_tickets_exception.dart';

class VendorSupportTicketsApiResponse {
  const VendorSupportTicketsApiResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final Map<String, dynamic> body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

class VendorSupportTicketsRemoteDataSource extends VendorApiTransport {
  VendorSupportTicketsRemoteDataSource({super.client});

  Future<VendorSupportTicketsApiResponse> list({
    required String token,
    int page = 1,
    int perPage = 30,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/support-tickets',
    ).replace(queryParameters: {'page': '$page', 'per_page': '$perPage'});

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorSupportTicketsException(message),
    );

    return VendorSupportTicketsApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorSupportTicketsApiResponse> show({
    required String token,
    required int ticketId,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/support-tickets/$ticketId',
    );

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorSupportTicketsException(message),
    );

    return VendorSupportTicketsApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorSupportTicketsApiResponse> create({
    required String token,
    required Map<String, dynamic> payload,
  }) async {
    final uri = BackendApiConfig.buildUri('/api/v1/vendor/support-tickets');

    final response = await send(
      () => client.post(
        uri,
        headers: buildHeaders(token),
        body: jsonEncode(payload),
      ),
      onTransportFailure: (message) =>
          throw VendorSupportTicketsException(message),
    );

    return VendorSupportTicketsApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorSupportTicketsApiResponse> reply({
    required String token,
    required int ticketId,
    required String body,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/support-tickets/$ticketId/replies',
    );

    final response = await send(
      () => client.post(
        uri,
        headers: buildHeaders(token),
        body: jsonEncode({'body': body}),
      ),
      onTransportFailure: (message) =>
          throw VendorSupportTicketsException(message),
    );

    return VendorSupportTicketsApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
