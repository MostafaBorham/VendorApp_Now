import 'package:connectivity_plus/connectivity_plus.dart';

/// Lets [VendorApiTransport] check for a device-level network connection
/// *before* attempting a request, rather than only discovering "offline"
/// after paying the full request timeout. A device can report a connection
/// type and still have no real internet access (e.g. a captive portal) — so
/// this only ever rules out the cheap, certain case of no radio connection at
/// all; a genuine transport failure is still handled by
/// [VendorApiTransport.send] itself either way.
///
/// An interface rather than a concrete `connectivity_plus` wrapper so tests
/// can supply a fake instead of exercising the real plugin's platform
/// channel, which has no implementation registered under `flutter test`.
abstract class NetworkConnectivity {
  const factory NetworkConnectivity() = _PlatformNetworkConnectivity;

  Future<bool> get isOnline;
}

class _PlatformNetworkConnectivity implements NetworkConnectivity {
  const _PlatformNetworkConnectivity();

  @override
  Future<bool> get isOnline async {
    final results = await Connectivity().checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }
}
