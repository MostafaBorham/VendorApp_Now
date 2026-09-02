import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Wraps an [http.Client] to print every request and response to the terminal
/// in debug builds, using a boxed layout similar to `pretty_dio_logger`.
///
/// Every HTTP verb the app uses (`get`/`post`/`put` and multipart uploads)
/// funnels through [http.BaseClient.send], so this single override captures all
/// vendor API traffic without touching any data source. It is installed once at
/// the `httpClientProvider` composition root.
///
/// In release builds it delegates straight to the inner client, so there is no
/// logging cost — and no risk of leaking tokens or payloads — in production.
class LoggingHttpClient extends http.BaseClient {
  LoggingHttpClient(this._inner, {this.isMuted});

  final http.Client _inner;

  /// Optional predicate for high-frequency traffic (e.g. the orders polling
  /// endpoint, which refreshes every 20s while the In Preparation / New tabs are
  /// open). When it returns `true` for a request, a *successful* request/response
  /// pair is not printed, keeping the terminal quiet. Transport errors and
  /// non-2xx responses are always logged so failures still surface.
  final bool Function(http.BaseRequest request)? isMuted;

  /// Width of the box borders. Long body lines wrap at this width so they stay
  /// inside the box instead of overflowing the terminal.
  static const int _width = 90;

  static final String _bottomBorder = '╚${'═' * _width}╝';

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (kReleaseMode) {
      return _inner.send(request);
    }

    final muted = isMuted?.call(request) ?? false;
    final stopwatch = Stopwatch()..start();
    if (!muted) {
      _printRequest(request);
    }

    final http.StreamedResponse response;
    try {
      response = await _inner.send(request);
    } catch (error) {
      stopwatch.stop();
      // Muted requests skipped the request box above; print it now so the error
      // still has context.
      if (muted) {
        _printRequest(request);
      }
      _printError(request, error, stopwatch.elapsedMilliseconds);
      rethrow;
    }

    // A streamed response body can only be read once, so buffer it, log it, then
    // hand a fresh stream back to the caller.
    final bytes = await response.stream.toBytes();
    stopwatch.stop();
    final isSuccess = response.statusCode >= 200 && response.statusCode < 300;
    if (!muted || !isSuccess) {
      if (muted) {
        _printRequest(request);
      }
      _printResponse(request, response, bytes, stopwatch.elapsedMilliseconds);
    }

    return http.StreamedResponse(
      Stream<List<int>>.value(bytes),
      response.statusCode,
      contentLength: response.contentLength,
      request: response.request,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  @override
  void close() => _inner.close();

  void _printRequest(http.BaseRequest request) {
    _log('');
    _log('╔╣ Request ║ ${request.method} ');
    _log('║  ${request.url}');
    _log(_bottomBorder);

    final query = request.url.queryParameters;
    if (query.isNotEmpty) {
      _log('╔ Query Parameters ');
      query.forEach((key, value) => _log('╟ $key: $value'));
      _log(_bottomBorder);
    }

    if (request.headers.isNotEmpty) {
      _log('╔ Headers ');
      request.headers.forEach((key, value) => _log('╟ $key: $value'));
      _log(_bottomBorder);
    }

    final body = _requestBody(request);
    if (body != null && body.trim().isNotEmpty) {
      _log('╔ Body ');
      _log('║');
      for (final line in _bodyLines(body)) {
        _log(line);
      }
      _log('║');
      _log(_bottomBorder);
    }
  }

  void _printResponse(
    http.BaseRequest request,
    http.StreamedResponse response,
    List<int> bytes,
    int elapsedMs,
  ) {
    final reason = response.reasonPhrase ?? '';
    _log('');
    _log(
      '╔╣ Response ║ ${request.method} ║ Status: ${response.statusCode} '
      '$reason ║ Time: $elapsedMs ms',
    );
    _log('║  ${request.url}');
    _log(_bottomBorder);

    _log('╔ Body');
    _log('║');
    for (final line in _bodyLines(_decodeBytes(bytes))) {
      _log(line);
    }
    _log('║');
    _log(_bottomBorder);
  }

  void _printError(http.BaseRequest request, Object error, int elapsedMs) {
    _log('');
    _log('╔╣ Response ║ ${request.method} ║ TRANSPORT ERROR ║ Time: $elapsedMs ms');
    _log('║  ${request.url}');
    _log(_bottomBorder);
    _log('╔ Error');
    _log('╟ $error');
    _log(_bottomBorder);
  }

  String? _requestBody(http.BaseRequest request) {
    if (request is http.Request) {
      return request.body;
    }
    if (request is http.MultipartRequest) {
      final fields = request.fields.isEmpty ? '{}' : '${request.fields}';
      final files = request.files
          .map(
            (file) => '${file.field}=<${file.filename ?? 'file'} ${file.length}b>',
          )
          .join(', ');
      return 'fields: $fields; files: [$files]';
    }
    return null;
  }

  /// Pretty-prints a JSON body (2-space indent) and prefixes every line with the
  /// box's vertical bar, wrapping lines wider than [_width]. Non-JSON bodies are
  /// printed verbatim with the same wrapping.
  List<String> _bodyLines(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      return const [];
    }

    String pretty;
    try {
      pretty = const JsonEncoder.withIndent('  ').convert(jsonDecode(trimmed));
    } on FormatException {
      pretty = trimmed;
    }

    final lines = <String>[];
    for (final raw in pretty.split('\n')) {
      final content = '   $raw';
      if (content.length <= _width) {
        lines.add('║$content');
      } else {
        for (var i = 0; i < content.length; i += _width) {
          final end = (i + _width < content.length) ? i + _width : content.length;
          lines.add('║${content.substring(i, end)}');
        }
      }
    }
    return lines;
  }

  String _decodeBytes(List<int> bytes) {
    if (bytes.isEmpty) {
      return '';
    }
    try {
      return utf8.decode(bytes, allowMalformed: true);
    } catch (_) {
      return '<${bytes.length} bytes>';
    }
  }

  void _log(String message) => debugPrint(message);
}
