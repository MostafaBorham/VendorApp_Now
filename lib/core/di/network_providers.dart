import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../network/logging_http_client.dart';
import '../network/poll_request_scope.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  // Every feature data source resolves its client here, so wrapping it once
  // gives the whole app terminal request/response logging in debug builds.
  final client = LoggingHttpClient(http.Client(), isMuted: _isPollingRequest);
  ref.onDispose(client.close);
  return client;
});

/// The orders list endpoint is polled every 20s while the New / In Preparation
/// tabs are open, so it would otherwise flood the terminal. Requests issued by a
/// background poll run inside [runAsPollRequest], so we silence *those*
/// specifically — the initial load, manual pull-to-refresh and retries hit the
/// same endpoint but are not in the poll zone, so they still log with timing.
/// Failures and non-2xx responses always log (see [LoggingHttpClient]).
bool _isPollingRequest(http.BaseRequest request) => isPollRequestZone;
