import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../services/crash_reporter.dart';
import 'network_connectivity.dart';

abstract class VendorApiTransport {
  VendorApiTransport({http.Client? client, NetworkConnectivity? connectivity})
    : client = client ?? http.Client(),
      _connectivity = connectivity ?? const NetworkConnectivity();

  static const Duration requestTimeout = Duration(seconds: 15);

  final http.Client client;
  final NetworkConnectivity _connectivity;

  void dispose() => client.close();

  Map<String, String> buildHeaders(String? token, {String? lang}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (lang != null && lang.isNotEmpty) 'lang': lang,
    };
  }

  static String? safeStringField(Map<String, dynamic> body, String key) {
    final value = body[key];
    return value is String ? value : null;
  }

  Map<String, dynamic> decodeBody(String body) {
    if (body.trim().isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } on FormatException {
      return <String, dynamic>{};
    }
  }

  Future<http.Response> send(
    Future<http.Response> Function() request, {
    required Never Function(String? message) onTransportFailure,
    Duration? timeout,
    int retries = 0,
    bool requireOnline = false,
  }) async {
    if (requireOnline) {
      bool isOnline;
      try {
        isOnline = await _connectivity.isOnline;
      } catch (_) {
        return onTransportFailure(null);
      }

      if (!isOnline) {
        return onTransportFailure(null);
      }
    }

    var attempt = 0;
    var backoff = const Duration(milliseconds: 300);

    while (true) {
      try {
        return await request().timeout(timeout ?? requestTimeout);
      } on http.ClientException catch (error) {
        if (attempt >= retries) {
          return onTransportFailure(error.message);
        }
      } on TimeoutException {
        if (attempt >= retries) {
          return onTransportFailure(null);
        }
      } catch (error, stack) {
        CrashReporter.recordError(
          error,
          stack,
          reason: 'VendorApiTransport.send: unrecognized error',
        );
        Error.throwWithStackTrace(error, stack);
      }

      attempt++;
      await Future<void>.delayed(backoff);
      backoff *= 2;
    }
  }
}
