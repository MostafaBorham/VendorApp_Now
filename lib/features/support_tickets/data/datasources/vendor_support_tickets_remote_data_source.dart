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

  /// The default 15s transport timeout assumes a small JSON body — nowhere
  /// near enough for `create()` when it carries base64-encoded images (up to
  /// 5 attachments at ~8MB raw each, ~53MB of base64 text). A slow mobile
  /// upload finishing just past 15s would otherwise report a false failure
  /// while the ticket is created successfully server-side anyway, inviting
  /// a retry that creates a duplicate ticket.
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
    final hasAttachments = payload['attachments'] is List &&
        (payload['attachments'] as List).isNotEmpty;

    final response = await send(
      () => client.post(
        uri,
        headers: buildHeaders(token),
        body: jsonEncode(payload),
      ),
      onTransportFailure: (message) =>
          throw VendorSupportTicketsException(message),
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
          throw VendorSupportTicketsException(message),
    );

    return VendorSupportTicketsApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  /// Fetches the raw bytes of an attachment's `download_url`. That endpoint
  /// sits behind the same bearer-token auth as the rest of this API, so a
  /// plain unauthenticated image loader (or an external browser) can't reach
  /// it — this issues the same authenticated request the app already uses
  /// everywhere else.
  Future<List<int>> download({required String token, required String url}) async {
    final requestedHost = Uri.tryParse(url)?.host;
    final trustedHost = BackendApiConfig.buildUri('/').host;
    if (requestedHost == null || requestedHost != trustedHost) {
      // Defense in depth: the bearer token must never be attached to a host
      // other than our own API, even though `url` only ever comes from this
      // same backend's own JSON response in normal operation.
      throw const VendorSupportTicketsException();
    }

    final response = await send(
      () => client.get(Uri.parse(url), headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorSupportTicketsException(message),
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
