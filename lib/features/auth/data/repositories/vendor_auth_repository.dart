import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../domain/exceptions/vendor_auth_exception.dart';
import '../models/vendor_login_result.dart';

class VendorAuthRepository {
  VendorAuthRepository({http.Client? client, LocalStorageService? localStorage})
    : _client = client ?? http.Client(),
      _localStorage = localStorage ?? LocalStorageService();

  static const String _vendorDashboardTokenCookie = 'vendor_dashboard_token';
  static const String _vendorDashboardActorCookie = 'vendor_dashboard_actor';
  static const String _vendorActorType = 'vendor';

  final http.Client _client;
  final LocalStorageService _localStorage;

  Future<VendorLoginResult> login({
    required String email,
    required String password,
  }) async {
    late http.Response response;

    try {
      response = await _client.post(
        BackendApiConfig.buildUri('/api/v1/auth/vendor/login'),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
          'remember': false,
        }),
      );
    } on http.ClientException catch (error) {
      throw VendorAuthException.network(error.message);
    } catch (_) {
      throw VendorAuthException.network();
    }

    final payload = _decodeBody(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final cookies = _extractCookies(response.headers['set-cookie']);
      final dashboardToken = cookies[_vendorDashboardTokenCookie];
      final actorType = cookies[_vendorDashboardActorCookie];

      if (dashboardToken == null ||
          dashboardToken.isEmpty ||
          actorType == null ||
          actorType.isEmpty) {
        throw VendorAuthException.server();
      }

      if (actorType != _vendorActorType) {
        throw VendorAuthException.vendorOnly();
      }

      await _localStorage.storeDashboardSession(
        token: dashboardToken,
        actorType: actorType,
      );

      final vendorData = payload['data'] is Map<String, dynamic>
          ? payload['data'] as Map<String, dynamic>
          : const <String, dynamic>{};
      final vendor = vendorData['vendor'] is Map<String, dynamic>
          ? vendorData['vendor'] as Map<String, dynamic>
          : const <String, dynamic>{};

      return VendorLoginResult(
        mustChangePassword: vendor['must_change_password'] == true,
        actorType: actorType,
      );
    }

    final message = payload['message'] as String?;

    switch (response.statusCode) {
      case 401:
      case 403:
      case 422:
        throw VendorAuthException.invalidCredentials(message);
      default:
        throw VendorAuthException.server(message);
    }
  }

  void dispose() {
    _client.close();
  }

  Map<String, dynamic> _decodeBody(String body) {
    if (body.trim().isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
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
