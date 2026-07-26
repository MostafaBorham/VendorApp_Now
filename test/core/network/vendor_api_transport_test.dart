import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/network_connectivity.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

class _FakeConnectivity implements NetworkConnectivity {
  const _FakeConnectivity({required this.online});

  final bool online;

  @override
  Future<bool> get isOnline async => online;
}

class _TestTransport extends VendorApiTransport {
  _TestTransport({super.connectivity});
}

class _RetryFailure implements Exception {}

void main() {
  group('VendorApiTransport.send retries', () {
    test('does not retry by default — one failure fails immediately', () async {
      var attempts = 0;
      final transport = _TestTransport();

      await expectLater(
        transport.send(() async {
          attempts++;
          throw http.ClientException('down');
        }, onTransportFailure: (message) => throw _RetryFailure()),
        throwsA(isA<_RetryFailure>()),
      );

      expect(attempts, 1);
    });

    test(
      'retries exactly `retries` additional times before giving up',
      () async {
        var attempts = 0;
        final transport = _TestTransport();

        await expectLater(
          transport.send(
            () async {
              attempts++;
              throw http.ClientException('down');
            },
            onTransportFailure: (message) => throw _RetryFailure(),
            retries: 2,
          ),
          throwsA(isA<_RetryFailure>()),
        );

        expect(attempts, 3);
      },
    );

    test(
      'succeeds without exhausting retries once the request recovers',
      () async {
        var attempts = 0;
        final transport = _TestTransport();

        final response = await transport.send(
          () async {
            attempts++;
            if (attempts < 3) {
              throw http.ClientException('down');
            }
            return http.Response('ok', 200);
          },
          onTransportFailure: (message) => throw _RetryFailure(),
          retries: 2,
        );

        expect(attempts, 3);
        expect(response.body, 'ok');
      },
    );

    test(
      'rethrows unexpected request-construction errors instead of mapping them as transport failures',
      () async {
        final transport = _TestTransport();

        await expectLater(
          transport.send(
            () async => throw StateError('broken request setup'),
            onTransportFailure: (message) => throw _RetryFailure(),
          ),
          throwsA(isA<StateError>()),
        );
      },
    );
  });

  group('VendorApiTransport.send requireOnline', () {
    test('skips the request entirely when the device is offline', () async {
      var requestCalled = false;
      final transport = _TestTransport(
        connectivity: const _FakeConnectivity(online: false),
      );

      await expectLater(
        transport.send(
          () async {
            requestCalled = true;
            return http.Response('ok', 200);
          },
          onTransportFailure: (message) => throw _RetryFailure(),
          requireOnline: true,
        ),
        throwsA(isA<_RetryFailure>()),
      );

      expect(requestCalled, isFalse);
    });

    test('attempts the request when the device is online', () async {
      var requestCalled = false;
      final transport = _TestTransport(
        connectivity: const _FakeConnectivity(online: true),
      );

      final response = await transport.send(
        () async {
          requestCalled = true;
          return http.Response('ok', 200);
        },
        onTransportFailure: (message) => throw _RetryFailure(),
        requireOnline: true,
      );

      expect(requestCalled, isTrue);
      expect(response.body, 'ok');
    });
  });
}
