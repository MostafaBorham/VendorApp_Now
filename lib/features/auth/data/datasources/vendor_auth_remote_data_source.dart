import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/exceptions/vendor_auth_exception.dart';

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

class VendorAuthRemoteDataSource extends VendorApiTransport {
  VendorAuthRemoteDataSource({super.client});

  static const Duration _uploadTimeout = Duration(seconds: 45);

  /// Name of the HttpOnly cookie carrying the vendor dashboard bearer token.
  static const String dashboardTokenCookie = 'vendor_dashboard_token';

  Future<VendorApiResponse> login({
    required String email,
    required String password,
    required bool remember,
  }) {
    return _post(
      '/api/v1/auth/vendor/login',
      body: {'email': email.trim(), 'password': password, 'remember': remember},
    );
  }

  Future<VendorApiResponse> fetchProfile(String token, {String? lang}) {
    return _get('/api/v1/vendor/profile', token: token, lang: lang);
  }

  Future<VendorApiResponse> updateProfile({
    required String token,
    String? name,
    String? nameLocale,
    String? phone,
    String? lang,
  }) {
    return _put(
      '/api/v1/vendor/profile',
      token: token,
      lang: lang,
      body: {
        if (name != null && nameLocale != null) 'name': {nameLocale: name},
        ...?phone == null ? null : {'phone': phone},
      },
    );
  }

  Future<VendorApiResponse> uploadLogo({
    required String token,
    required String imagePath,
    String? lang,
  }) {
    return _wrap(() async {
      final request = http.MultipartRequest(
        'POST',
        BackendApiConfig.buildUri('/api/v1/vendor/profile/logo'),
      );

      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $token';
      if (lang != null && lang.isNotEmpty) {
        request.headers['lang'] = lang;
      }
      request.files.add(await http.MultipartFile.fromPath('image', imagePath));

      final streamedResponse = await client.send(request);
      return http.Response.fromStream(streamedResponse);
    }, timeout: _uploadTimeout);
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

  Future<VendorApiResponse> updateStoreStatus({
    required String token,
    required bool isOpen,
  }) {
    return _put(
      '/api/v1/vendor/store-status',
      token: token,
      body: {'is_open': isOpen},
    );
  }

  Future<VendorApiResponse> _get(String path, {String? token, String? lang}) {
    return _wrap(
      () => client.get(
        BackendApiConfig.buildUri(path),
        headers: buildHeaders(token, lang: lang),
      ),
      retries: 2,
    );
  }

  Future<VendorApiResponse> _post(
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    return _wrap(
      () => client.post(
        BackendApiConfig.buildUri(path),
        headers: buildHeaders(token),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<VendorApiResponse> _put(
    String path, {
    Map<String, dynamic>? body,
    String? token,
    String? lang,
  }) {
    return _wrap(
      () => client.put(
        BackendApiConfig.buildUri(path),
        headers: buildHeaders(token, lang: lang),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Future<VendorApiResponse> _wrap(
    Future<http.Response> Function() request, {
    int retries = 0,
    Duration? timeout,
  }) async {
    final response = await send(
      request,
      onTransportFailure: (message) =>
          throw VendorAuthException.network(message),
      retries: retries,
      timeout: timeout,
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
      cookies: _extractCookies(response.headers['set-cookie']),
    );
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
