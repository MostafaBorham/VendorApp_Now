/// Raw HTTP response envelope shared by every vendor-facing remote data source:
/// the [statusCode] and decoded JSON [body], plus any Set-Cookie values the auth
/// flows need ([cookies]). Each feature previously declared its own identical
/// copy of this holder; [cookies] defaults to empty so the non-auth callers are
/// unaffected.
class VendorApiResponse {
  const VendorApiResponse({
    required this.statusCode,
    required this.body,
    this.cookies = const {},
  });

  final int statusCode;
  final Map<String, dynamic> body;
  final Map<String, String> cookies;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}
