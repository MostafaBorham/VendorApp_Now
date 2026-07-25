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
  ApplicationInformationRemoteDataSource({super.client, super.connectivity});

  /// `GET /api/v1/application-information?scope=vendor` — returns the
  /// vendor app's Privacy Policy and Terms & Conditions copy (plus FAQs,
  /// unused here).
  Future<ApplicationInformationApiResponse> fetchVendorInformation() async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/application-information',
    ).replace(queryParameters: {'scope': 'vendor'});

    final response = await send(
      () => client.get(uri, headers: buildHeaders(null)),
      onTransportFailure: (_) =>
          throw const LegalContentException.transportFailure(),
      // Safe to retry: a plain GET against public, read-only reference
      // content, so a flaky connection gets a couple of spaced-out retries
      // before the user sees an error screen. Each attempt gets a shorter
      // timeout than the shared 15s default — with 3 attempts total, using
      // the default would let a single very-slow-but-not-dead connection
      // stall the error screen for up to ~46s; 6s keeps the worst case
      // (3 attempts + backoff) under 20s while still giving a flaky
      // connection more than one chance.
      timeout: const Duration(seconds: 6),
      retries: 2,
      // Skip the request (and its timeout) entirely when the device has no
      // network connection at all — the repository already falls back to
      // cached content for a network failure either way.
      requireOnline: true,
    );

    return ApplicationInformationApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
