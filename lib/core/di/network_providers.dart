import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../network/logging_http_client.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  // Every feature data source resolves its client here, so wrapping it once
  // gives the whole app terminal request/response logging in debug builds.
  final client = LoggingHttpClient(http.Client());
  ref.onDispose(client.close);
  return client;
});
