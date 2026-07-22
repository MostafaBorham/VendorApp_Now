import 'dart:convert';

import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/exceptions/vendor_complaints_exception.dart';

class VendorComplaintsApiResponse {
  const VendorComplaintsApiResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final Map<String, dynamic> body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

class VendorComplaintsRemoteDataSource extends VendorApiTransport {
  VendorComplaintsRemoteDataSource({super.client});

  Future<VendorComplaintsApiResponse> submit({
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
      onTransportFailure: (message) => throw VendorComplaintsException(message),
    );

    return VendorComplaintsApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
