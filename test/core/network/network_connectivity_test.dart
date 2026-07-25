import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/network/network_connectivity.dart';

/// `connectivity_plus`'s `MethodChannelConnectivity` talks to
/// `dev.fluttercommunity.plus/connectivity` via a `check` method call that
/// returns a `List<String>` of connection types — mocked here directly
/// rather than pulling in the real plugin's platform channel, which has no
/// implementation registered under `flutter test`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('dev.fluttercommunity.plus/connectivity');

  void mockCheckResult(List<String> result) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'check') return result;
          return null;
        });
  }

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('NetworkConnectivity', () {
    test(
      'isOnline is true when the device reports a wifi connection',
      () async {
        mockCheckResult(['wifi']);

        expect(await const NetworkConnectivity().isOnline, isTrue);
      },
    );

    test(
      'isOnline is true when at least one reported result is not none',
      () async {
        mockCheckResult(['none', 'mobile']);

        expect(await const NetworkConnectivity().isOnline, isTrue);
      },
    );

    test('isOnline is false when the device reports no connection', () async {
      mockCheckResult(['none']);

      expect(await const NetworkConnectivity().isOnline, isFalse);
    });

    test(
      'isOnline is false when the platform reports an empty result',
      () async {
        mockCheckResult([]);

        expect(await const NetworkConnectivity().isOnline, isFalse);
      },
    );
  });
}
