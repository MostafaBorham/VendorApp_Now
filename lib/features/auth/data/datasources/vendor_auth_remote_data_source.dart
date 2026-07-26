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

  /// `PUT /api/v1/vendor/profile` — [name] is sent under a single
  /// [nameLocale] key rather than both `ar`/`en` at once: the backend
  /// validates `name.ar`/`name.en` independently ("sometimes"), so a partial
  /// object only overwrites that one language's translation and leaves the
  /// other exactly as it was — correct here since this app's edit form only
  /// ever exposes one name field, not a per-language pair.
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
        if (phone != null) 'phone': phone,
      },
    );
  }

  /// `POST /api/v1/vendor/profile/logo` — multipart upload; the backend's
  /// `UpdateVendorImageRequest` requires the file under the field name
  /// `image` specifically (also shared with the cover-image endpoint).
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
      // Deliberately not `buildHeaders(token)` here: that sets
      // `Content-Type: application/json`, which would stomp the
      // `multipart/form-data; boundary=...` content type `http.MultipartRequest`
      // otherwise sets for itself from `request.files`.
      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $token';
      if (lang != null && lang.isNotEmpty) {
        request.headers['lang'] = lang;
      }
      request.files.add(await http.MultipartFile.fromPath('image', imagePath));

      final streamedResponse = await client.send(request);
      return http.Response.fromStream(streamedResponse);
    });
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
    Future<http.Response> Function() request,
  ) async {
    final response = await send(
      request,
      onTransportFailure: (message) =>
          throw VendorAuthException.network(message),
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
