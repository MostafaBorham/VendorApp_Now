import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/core/network/logging_http_client.dart';

void main() {
  group('LoggingHttpClient', () {
    late List<String> logs;
    late DebugPrintCallback originalDebugPrint;

    setUp(() {
      logs = [];
      originalDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) logs.add(message);
      };
    });

    tearDown(() => debugPrint = originalDebugPrint);

    test('passes the response body through unchanged to the caller', () async {
      final inner = MockClient((request) async {
        return http.Response('{"ok":true}', 200);
      });
      final client = LoggingHttpClient(inner);

      final response = await client.post(
        Uri.parse('https://example.com/api'),
        body: jsonEncode({'email': 'a@b.com'}),
      );

      // Buffering the stream for logging must not corrupt what the caller reads.
      expect(response.statusCode, 200);
      expect(response.body, '{"ok":true}');
    });

    test('prints the boxed request and response headers', () async {
      final inner = MockClient((request) async => http.Response('{}', 200));
      final client = LoggingHttpClient(inner);

      await client.get(Uri.parse('https://example.com/orders?page=1'));

      final joined = logs.join('\n');
      expect(joined.contains('╔╣ Request ║ GET'), isTrue);
      expect(joined.contains('║  https://example.com/orders?page=1'), isTrue);
      expect(joined.contains('╔ Query Parameters'), isTrue);
      expect(joined.contains('╟ page: 1'), isTrue);
      expect(joined.contains('╔╣ Response ║ GET ║ Status: 200'), isTrue);
    });

    test('prints the Authorization token in full (not redacted)', () async {
      final inner = MockClient((request) async => http.Response('{}', 200));
      final client = LoggingHttpClient(inner);

      const token = 'Bearer 1624|YwxjZQcaXYi5kcqi6AUtNrirnjaZsj7vjVuTckGJ';
      await client.get(
        Uri.parse('https://example.com/profile'),
        headers: {'Authorization': token},
      );

      expect(logs.any((l) => l.contains('╟ Authorization: $token')), isTrue);
    });

    test('pretty-prints a JSON response body inside the box', () async {
      final inner = MockClient(
        (request) async => http.Response('{"success":true,"data":{"id":4}}', 200),
      );
      final client = LoggingHttpClient(inner);

      await client.get(Uri.parse('https://example.com/x'));

      final joined = logs.join('\n');
      expect(joined.contains('╔ Body'), isTrue);
      // 2-space indented, box-prefixed JSON lines.
      expect(logs.any((l) => l.contains('"success": true')), isTrue);
      expect(logs.every((l) => !l.startsWith('{')), isTrue);
    });

    test('silences a successful request when isMuted returns true', () async {
      final inner = MockClient((request) async => http.Response('{}', 200));
      final client = LoggingHttpClient(inner, isMuted: (_) => true);

      final response = await client.get(Uri.parse('https://example.com/poll'));

      // Caller still gets the real response...
      expect(response.statusCode, 200);
      // ...but nothing was printed for the successful poll.
      expect(logs, isEmpty);
    });

    test('still logs a muted request when the response is not 2xx', () async {
      final inner = MockClient((request) async => http.Response('{}', 500));
      final client = LoggingHttpClient(inner, isMuted: (_) => true);

      await client.get(Uri.parse('https://example.com/poll'));

      final joined = logs.join('\n');
      // Both the request (for context) and the failing response are printed.
      expect(joined.contains('╔╣ Request ║ GET'), isTrue);
      expect(joined.contains('╔╣ Response ║ GET ║ Status: 500'), isTrue);
    });

    test('still logs a muted request that throws a transport error', () async {
      final inner = MockClient((request) async {
        throw http.ClientException('connection reset');
      });
      final client = LoggingHttpClient(inner, isMuted: (_) => true);

      await expectLater(
        client.get(Uri.parse('https://example.com/poll')),
        throwsA(isA<http.ClientException>()),
      );
      expect(logs.any((l) => l.contains('╔╣ Request ║ GET')), isTrue);
      expect(logs.any((l) => l.contains('TRANSPORT ERROR')), isTrue);
    });

    test('prints a transport error and rethrows it', () async {
      final inner = MockClient((request) async {
        throw http.ClientException('connection reset');
      });
      final client = LoggingHttpClient(inner);

      await expectLater(
        client.get(Uri.parse('https://example.com/x')),
        throwsA(isA<http.ClientException>()),
      );
      expect(logs.any((l) => l.contains('TRANSPORT ERROR')), isTrue);
    });
  });
}
