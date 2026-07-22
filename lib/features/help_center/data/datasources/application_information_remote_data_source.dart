import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/exceptions/legal_content_exception.dart';

/// Raw result of an Application Information API call — status code and
/// decoded body only, with no interpretation applied.
class ApplicationInformationApiResponse {
  const ApplicationInformationApiResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final Map<String, dynamic> body;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// Transport layer for the backend's public Application Information
/// endpoint — the same content admins manage for the About page and FAQs,
/// scoped per app (`vendor`, `user`, `admin`, `delivery`).
///
/// Unlike the other `Vendor*RemoteDataSource` classes, this endpoint needs no
/// bearer token: it is public, read-only reference content.
class ApplicationInformationRemoteDataSource extends VendorApiTransport {
  ApplicationInformationRemoteDataSource({super.client});

  /// `GET /api/v1/application-information?scope=vendor` — returns the
  /// vendor app's Privacy Policy and Terms & Conditions copy (plus FAQs,
  /// unused here).
  Future<ApplicationInformationApiResponse> fetchVendorInformation() async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/application-information',
    ).replace(queryParameters: {'scope': 'vendor'});

    final response = await send(
      () => client.get(uri, headers: buildHeaders(null)),
      onTransportFailure: (_) => throw const LegalContentException.transportFailure(),
    );

    return ApplicationInformationApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
