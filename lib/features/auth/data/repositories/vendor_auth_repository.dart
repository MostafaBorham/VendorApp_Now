import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_auth_exception.dart';
import '../models/vendor_session.dart';

class VendorAuthRepository {
  VendorAuthRepository({http.Client? client, VendorSessionStore? localStorage})
    : _client = client ?? http.Client(),
      _localStorage = localStorage ?? LocalStorageService();

  static const String _vendorDashboardTokenCookie = 'vendor_dashboard_token';
  static const String _vendorActorType = 'vendor';

  final http.Client _client;
  final VendorSessionStore _localStorage;

  Future<VendorSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _send(
      () => _client.post(
        BackendApiConfig.buildUri('/api/v1/auth/vendor/login'),
        headers: _jsonHeaders(),
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
          'remember': false,
        }),
      ),
    );

    final payload = _decodeBody(response.body);
    final cookies = _extractCookies(response.headers['set-cookie']);
    final dashboardToken = cookies[_vendorDashboardTokenCookie];

    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwFromResponse(response.statusCode, payload);
    }

    if (dashboardToken == null || dashboardToken.isEmpty) {
      throw VendorAuthException.server();
    }

    await _localStorage.storeDashboardSession(
      token: dashboardToken,
      actorType: _vendorActorType,
    );

    return _parseSession(payload, tokenOverride: dashboardToken);
  }

  Future<VendorSession?> restoreSession() async {
    final token = await _localStorage.getClientToken();
    final actorType = await _localStorage.getDashboardActorType();

    if (token == null || token.isEmpty || actorType != _vendorActorType) {
      await clearSession();
      return null;
    }

    final response = await _send(
      () => _client.get(
        BackendApiConfig.buildUri('/api/v1/vendor/profile'),
        headers: _authorizedJsonHeaders(token),
      ),
    );

    final payload = _decodeBody(response.body);

    if (response.statusCode == 401 || response.statusCode == 423) {
      await clearSession();

      if (response.statusCode == 401) {
        return null;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwFromResponse(response.statusCode, payload);
    }

    return _parseSession(payload, tokenOverride: token);
  }

  Future<void> changePassword({
    required String password,
    String? email,
    String? code,
  }) async {
    final isPasswordResetFlow =
        email != null &&
        email.trim().isNotEmpty &&
        code != null &&
        code.trim().isNotEmpty;

    late final http.Response response;

    if (isPasswordResetFlow) {
      response = await _send(
        () => _client.post(
          BackendApiConfig.buildUri('/api/v1/auth/vendor/password/reset'),
          headers: _jsonHeaders(),
          body: jsonEncode({
            'email': email.trim(),
            'code': code.trim(),
            'password': password,
            'password_confirmation': password,
          }),
        ),
      );
    } else {
      final token = await _localStorage.getClientToken();

      if (token == null || token.isEmpty) {
        throw VendorAuthException.invalidCredentials();
      }

      response = await _send(
        () => _client.post(
          BackendApiConfig.buildUri('/api/v1/auth/vendor/password/change'),
          headers: _authorizedJsonHeaders(token),
          body: jsonEncode({
            'password': password,
            'password_confirmation': password,
          }),
        ),
      );
    }

    final payload = _decodeBody(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwFromResponse(response.statusCode, payload);
    }

    if (isPasswordResetFlow) {
      return;
    }

    final token = await _localStorage.getClientToken();
    final refreshedSession = _parseSession(payload, tokenOverride: token ?? '');

    await _localStorage.storeDashboardSession(
      token: refreshedSession.token,
      actorType: refreshedSession.actorType,
    );
  }

  Future<void> requestPasswordResetOtp({required String email}) async {
    final response = await _send(
      () => _client.post(
        BackendApiConfig.buildUri('/api/v1/auth/vendor/password/reset/request'),
        headers: _jsonHeaders(),
        body: jsonEncode({'email': email.trim()}),
      ),
    );

    final payload = _decodeBody(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      _throwFromResponse(response.statusCode, payload);
    }
  }

  Future<void> logout() async {
    final token = await _localStorage.getClientToken();

    try {
      if (token != null && token.isNotEmpty) {
        final response = await _send(
          () => _client.post(
            BackendApiConfig.buildUri('/api/v1/auth/vendor/logout'),
            headers: _authorizedJsonHeaders(token),
          ),
        );

        if (response.statusCode != 401 &&
            (response.statusCode < 200 || response.statusCode >= 300)) {
          _throwFromResponse(response.statusCode, _decodeBody(response.body));
        }
      }
    } on VendorAuthException {
      // Local logout is authoritative for the app. Remote revocation is best-effort.
    } finally {
      await clearSession();
    }
  }

  Future<void> clearSession() async {
    await _localStorage.deleteDashboardSession();
  }

  void dispose() {
    _client.close();
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request();
    } on http.ClientException catch (error) {
      throw VendorAuthException.network(error.message);
    } catch (_) {
      throw VendorAuthException.network();
    }
  }

  Map<String, String> _jsonHeaders() {
    return const {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  Map<String, String> _authorizedJsonHeaders(String token) {
    return {..._jsonHeaders(), 'Authorization': 'Bearer $token'};
  }

  Map<String, dynamic> _decodeBody(String body) {
    if (body.trim().isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  VendorSession _parseSession(
    Map<String, dynamic> payload, {
    required String tokenOverride,
  }) {
    final vendor = _vendorData(payload);
    return VendorSession(
      token: tokenOverride,
      actorType: _vendorActorType,
      vendorId: _vendorIdFromPayload(payload),
      email: _vendorEmailFromPayload(payload),
      mustChangePassword: vendor['must_change_password'] == true,
    );
  }

  Map<String, dynamic> _vendorData(Map<String, dynamic> payload) {
    final data = payload['data'] is Map<String, dynamic>
        ? payload['data'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return data['vendor'] is Map<String, dynamic>
        ? data['vendor'] as Map<String, dynamic>
        : const <String, dynamic>{};
  }

  int _vendorIdFromPayload(Map<String, dynamic> payload) {
    final vendor = _vendorData(payload);
    final rawId = vendor['id'];

    if (rawId is int) {
      return rawId;
    }

    return int.tryParse('$rawId') ?? 0;
  }

  String _vendorEmailFromPayload(
    Map<String, dynamic> payload, {
    String fallback = '',
  }) {
    final vendor = _vendorData(payload);
    final email = vendor['email'];

    return email is String && email.isNotEmpty ? email : fallback;
  }

  Never _throwFromResponse(int statusCode, Map<String, dynamic> payload) {
    final message = payload['message'] as String?;

    switch (statusCode) {
      case 401:
        throw VendorAuthException.invalidCredentials(message);
      case 409:
        throw VendorAuthException.mustChangePassword(message);
      case 422:
        if (_hasValidationErrors(payload)) {
          throw VendorAuthException.validation(message);
        }
        throw VendorAuthException.invalidOtp(message);
      case 423:
        throw VendorAuthException.suspended(message);
      case 403:
        throw VendorAuthException.vendorOnly(message);
      case 429:
        throw VendorAuthException.rateLimited(message);
      default:
        throw VendorAuthException.server(message);
    }
  }

  bool _hasValidationErrors(Map<String, dynamic> payload) {
    return payload['errors'] is Map && (payload['errors'] as Map).isNotEmpty;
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
        cookies[name] = value;
      }
    }

    return cookies;
  }
}
