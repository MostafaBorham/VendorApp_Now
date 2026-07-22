abstract final class BackendApiConfig {
  static const String _defaultBaseUrl = 'https://www.now-delivery.com';
  static const String _baseUrlOverride = String.fromEnvironment(
    'VENDOR_API_BASE_URL',
  );

  static String get baseUrl {
    if (_baseUrlOverride.isNotEmpty) {
      return _baseUrlOverride;
    }

    return _defaultBaseUrl;
  }

  static Uri buildUri(String path) {
    final normalizedBaseUrl = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBaseUrl$normalizedPath');
  }
}
