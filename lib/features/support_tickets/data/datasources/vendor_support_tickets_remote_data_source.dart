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

  static const Duration _uploadTimeout = Duration(seconds: 90);

  Future<VendorSupportTicketsApiResponse> list({
    required String token,
    int page = 1,
    int perPage = 30,
    String search = '',
    String? status,
  }) async {
    final trimmedSearch = search.trim();
    final uri = BackendApiConfig.buildUri('/api/v1/vendor/support-tickets')
        .replace(
          queryParameters: {
            'page': '$page',
            'per_page': '$perPage',
            if (trimmedSearch.isNotEmpty) 'search': trimmedSearch,
            'status': ?status,
          },
        );

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorSupportTicketsException.transportFailure(message),
      retries: 2,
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
          throw VendorSupportTicketsException.transportFailure(message),
      retries: 2,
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
    final hasAttachments =
        payload['attachments'] is List &&
        (payload['attachments'] as List).isNotEmpty;

    final response = await send(
      () => client.post(
        uri,
        headers: buildHeaders(token),
        body: jsonEncode(payload),
      ),
      onTransportFailure: (message) =>
          throw VendorSupportTicketsException.transportFailure(message),
      timeout: hasAttachments ? _uploadTimeout : null,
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
          throw VendorSupportTicketsException.transportFailure(message),
    );

    return VendorSupportTicketsApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<List<int>> download({
    required String token,
    required String url,
  }) async {
    final requestedHost = Uri.tryParse(url)?.host;
    final trustedHost = BackendApiConfig.buildUri('/').host;
    if (requestedHost == null || requestedHost != trustedHost) {
      throw const VendorSupportTicketsException();
    }

    final response = await send(
      () => client.get(Uri.parse(url), headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorSupportTicketsException.transportFailure(message),
      retries: 2,
    );

    if (response.statusCode == 401) {
      throw const VendorSupportTicketsException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw VendorSupportTicketsException(null, response.statusCode);
    }

    return response.bodyBytes;
  }
}
