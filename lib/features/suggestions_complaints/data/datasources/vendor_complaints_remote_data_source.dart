import 'dart:convert';

import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_response.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/exceptions/vendor_complaints_exception.dart';

class VendorComplaintsRemoteDataSource extends VendorApiTransport {
  VendorComplaintsRemoteDataSource({super.client});

  Future<VendorApiResponse> submit({
    required String token,
    required Map<String, dynamic> payload,
  }) async {
    final uri = BackendApiConfig.buildUri('/api/v1/vendor/complaints');

    final response = await send(
      () => client.post(
        uri,
        headers: buildHeaders(token),
        body: jsonEncode(payload),
      ),
      onTransportFailure: (message) =>
          throw VendorComplaintsException.transportFailure(message),
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> fetchMySubmissions({
    required String token,
    required int page,
    required int perPage,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/vendor/complaints',
    ).replace(queryParameters: {'page': '$page', 'per_page': '$perPage'});

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorComplaintsException.transportFailure(message),
      retries: 2,
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
