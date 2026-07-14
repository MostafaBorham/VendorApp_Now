import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';

import '../../domain/exceptions/vendor_auth_exception.dart';

/// Raw result of a vendor auth HTTP call: the status code, decoded JSON body
/// and any `Set-Cookie` values — with no interpretation applied. Turning a
/// status code into a domain exception is the repository's decision, not the
/// transport's.
class VendorApiResponse {
  const VendorApiResponse({
    required this.statusCode,
    required this.body,
    required this.cookies,
  });

  final int statusCode;
  final Map<String, dynamic> body;
  final Map<String, String> cookies;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// Transport layer for the vendor auth endpoints.
///
/// Responsible only for issuing requests, applying a timeout, decoding the
/// body and extracting cookies. Transport failures (network down, timeout,
/// unparseable body) surface as [VendorAuthException.network]; HTTP status
/// codes are passed through untouched for the repository to interpret.
class VendorAuthRemoteDataSource {
  VendorAuthRemoteDataSource({http.Client? client})
    : _client = client ?? http.Client();

  /// Name of the HttpOnly cookie carrying the vendor dashboard bearer token.
  static const String dashboardTokenCookie = 'vendor_dashboard_token';

  static const Duration _requestTimeout = Duration(seconds: 15);

  final http.Client _client;

  Future<VendorApiResponse> login({
    required String email,
    required String password,
    required bool remember,
  }) {
    return _post(
      '/api/v1/auth/vendor/login',
      body: {
        'email': email.trim(),
        'password': password,
        'remember': remember,
      },
    );
  }

  Future<VendorApiResponse> fetchProfile(String token) {
    return _get('/api/v1/vendor/profile', token: token);
  }

  Future<VendorApiResponse> requestPasswordResetOtp(String email) {
    return _post(
      '/api/v1/auth/vendor/password/reset/request-otp',
      body: {'email': email.trim()},
    );
  }

  Future<VendorApiResponse> verifyPasswordResetOtp({
    required String email,
    required String code,
  }) {
    return _post(
      '/api/v1/auth/vendor/password/reset/verify-otp',
      body: {'email': email.trim(), 'code': code.trim()},
    );
  }

  Future<VendorApiResponse> resetPassword({
    required String email,
    required String resetToken,
    required String password,
  }) {
    return _post(
      '/api/v1/auth/vendor/password/reset',
      body: {
        'email': email.trim(),
        'reset_token': resetToken.trim(),
        'password': password,
        'password_confirmation': password,
      },
    );
  }

  Future<VendorApiResponse> changePassword({
    required String token,
    required String password,
  }) {
    return _post(
      '/api/v1/auth/vendor/password/change',
      token: token,
      body: {'password': password, 'password_confirmation': password},
    );
  }

  Future<VendorApiResponse> logout(String token) {
    return _post('/api/v1/auth/vendor/logout', token: token);
  }

  void dispose() => _client.close();

  Future<VendorApiResponse> _get(String path, {String? token}) {
    return _send(
      () => _client.get(BackendApiConfig.buildUri(path), headers: _headers(token)),
    );
  }

  Future<VendorApiResponse> _post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    return _send(
      () => _client.post(
        BackendApiConfig.buildUri(path),
        headers: _headers(token),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<VendorApiResponse> _send(
    Future<http.Response> Function() request,
  ) async {
    late final http.Response response;

    try {
      response = await request().timeout(_requestTimeout);
    } on http.ClientException catch (error) {
      throw VendorAuthException.network(error.message);
    } on TimeoutException {
      throw VendorAuthException.network();
    } catch (_) {
      throw VendorAuthException.network();
    }

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: _decodeBody(response.body),
      cookies: _extractCookies(response.headers['set-cookie']),
    );
  }

  Map<String, String> _headers(String? token) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decodeBody(String body) {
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

  Map<String, String> _extractCookies(String? rawSetCookieHeader) {
    if (rawSetCookieHeader == null || rawSetCookieHeader.trim().isEmpty) {
      return const <String, String>{};
    }

    final normalized = rawSetCookieHeader.replaceAllMapped(
      RegExp(r',\s(?=[A-Za-z0-9_\-]+=)'),
      (_) => '||',
    );

    final cookies = <String, String>{};

    for (final cookie in normalized.split('||')) {
      final firstSegment = cookie.split(';').first.trim();
      final separatorIndex = firstSegment.indexOf('=');

      if (separatorIndex <= 0) {
        continue;
      }

      final name = firstSegment.substring(0, separatorIndex).trim();
      final value = firstSegment.substring(separatorIndex + 1).trim();

      if (name.isNotEmpty && value.isNotEmpty) {
        cookies[name] = Uri.decodeComponent(value);
      }
    }

    return cookies;
  }
}
