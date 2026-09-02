import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../network/logging_http_client.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  // Every feature data source resolves its client here, so wrapping it once
  // gives the whole app terminal request/response logging in debug builds.
  final client = LoggingHttpClient(http.Client(), isMuted: _isPollingRequest);
  ref.onDispose(client.close);
  return client;
});

/// The orders list endpoint (`GET /api/v1/vendor/orders`) is polled every 20s
/// while the New / In Preparation tabs are open, so it would otherwise flood the
/// terminal. Successful polls are silenced; failures still log. Order detail,
/// timeline and status endpoints (`/orders/{uuid}/...`) keep full logging.
bool _isPollingRequest(http.BaseRequest request) =>
    request.method == 'GET' && request.url.path == '/api/v1/vendor/orders';
