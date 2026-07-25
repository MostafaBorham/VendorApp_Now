import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Shared HTTP transport plumbing for the app's `Vendor*RemoteDataSource`
/// classes: the client instance, request timeout, bearer-token headers, and
/// safe JSON body decoding — previously duplicated near-verbatim across the
/// auth, orders and products data sources. Each subclass still owns its own
/// endpoints and response-wrapping, and maps a transport-level failure
/// (network down, timeout, unparseable response) onto its own domain
/// exception via [send]'s `onTransportFailure`. HTTP status codes are left
/// untouched for each repository to interpret — this class only concerns
/// itself with getting a response back or failing to.
abstract class VendorApiTransport {
  VendorApiTransport({http.Client? client}) : client = client ?? http.Client();

  static const Duration requestTimeout = Duration(seconds: 15);

  final http.Client client;

  void dispose() => client.close();

  Map<String, String> buildHeaders(String? token) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> decodeBody(String body) {
    if (body.trim().isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } on FormatException {
      // A non-JSON body (e.g. an HTML error page) is treated as empty so the
      // repository falls back to status-code-based error handling.
      return <String, dynamic>{};
    }
  }

  /// Runs [request], applying the shared timeout and mapping any transport
  /// failure onto [onTransportFailure] (which each subclass implements to
  /// throw its own domain exception). Returns the raw response for the
  /// caller to wrap in its own module-specific response type.
  Future<http.Response> send(
    Future<http.Response> Function() request, {
    required Never Function(String? message) onTransportFailure,
    Duration? timeout,
  }) async {
    try {
      return await request().timeout(timeout ?? requestTimeout);
    } on http.ClientException catch (error) {
      return onTransportFailure(error.message);
    } on TimeoutException {
      return onTransportFailure(null);
    } catch (_) {
      return onTransportFailure(null);
    }
  }
}
