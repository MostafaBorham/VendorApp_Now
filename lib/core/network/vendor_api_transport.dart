import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../services/crash_reporter.dart';
import 'network_connectivity.dart';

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
  VendorApiTransport({http.Client? client, NetworkConnectivity? connectivity})
    : client = client ?? http.Client(),
      _connectivity = connectivity ?? const NetworkConnectivity();

  static const Duration requestTimeout = Duration(seconds: 15);

  final http.Client client;
  final NetworkConnectivity _connectivity;

  void dispose() => client.close();

  /// [lang] is omitted by default — unchanged behaviour for every existing
  /// call site. Pass the app's current locale code (`'ar'`/`'en'`) for
  /// endpoints whose response embeds server-localized text (e.g. a vendor's
  /// city name), so the backend resolves it to the language actually shown
  /// in the app rather than its own default locale.
  Map<String, String> buildHeaders(String? token, {String? lang}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (lang != null && lang.isNotEmpty) 'lang': lang,
    };
  }

  /// Extracts a string field from a decoded JSON body, defensively — the
  /// backend is a boundary this app doesn't control, and fields like
  /// `message` have been observed as a plain string in most responses but
  /// could in principle come back as something else (a localized
  /// `{"en": ..., "ar": ...}` object, null, a number). Returns null for
  /// anything that isn't actually a String, instead of letting an unchecked
  /// cast throw a raw `TypeError` that would bypass the caller's own
  /// exception-handling entirely.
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
      // A non-JSON body (e.g. an HTML error page) is treated as empty so the
      // repository falls back to status-code-based error handling.
      return <String, dynamic>{};
    }
  }

  /// Runs [request], applying the shared timeout and mapping any transport
  /// failure onto [onTransportFailure] (which each subclass implements to
  /// throw its own domain exception). Returns the raw response for the
  /// caller to wrap in its own module-specific response type.
  ///
  /// [retries] is 0 by default — a transport failure fails immediately,
  /// exactly as before this parameter existed. Pass a positive value only
  /// for requests safe to repeat without side effects (idempotent reads);
  /// each retry backs off with doubling delay (300ms, 600ms, 1200ms, ...) so
  /// a flaky connection gets a few spaced-out chances before giving up
  /// rather than hammering the backend immediately.
  ///
  /// [requireOnline] is false by default — unchanged behaviour. Pass true to
  /// check the device's network connectivity before even attempting
  /// [request]: when there's no connection at all, this fails immediately as
  /// a transport failure instead of waiting out the full [timeout] to learn
  /// the same thing. A positive connectivity check is not proof of real
  /// internet access (a captive portal still reports "connected"), so this
  /// only ever short-circuits the definite-offline case — [request] is still
  /// what determines success otherwise.
  Future<http.Response> send(
    Future<http.Response> Function() request, {
    required Never Function(String? message) onTransportFailure,
    Duration? timeout,
    int retries = 0,
    bool requireOnline = false,
  }) async {
    if (requireOnline) {
      // Routed through the same onTransportFailure mapping as the request
      // itself: connectivity_plus is a platform channel and can throw (a
      // PlatformException/MissingPluginException on some OEM ROMs, or
      // during a hot-restart edge case) — that must not escape as a raw,
      // unmapped exception bypassing every caller's domain-exception catch.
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
        // Anything reaching this branch isn't a recognized transport failure
        // (http.ClientException/TimeoutException) — it could just as easily
        // be a bug inside the caller's `request()` closure (a bad cast, a
        // null deref). Still surfaced to the user as a connection problem
        // (existing behaviour, so callers keep working offline-first), but
        // now at least logged instead of discarded outright.
        CrashReporter.recordError(
          error,
          stack,
          reason: 'VendorApiTransport.send: unrecognized error',
        );
        if (attempt >= retries) {
          return onTransportFailure(null);
        }
      }

      attempt++;
      await Future<void>.delayed(backoff);
      backoff *= 2;
    }
  }
}
