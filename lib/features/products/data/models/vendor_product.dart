/// A single row of the vendor's own product catalogue, as returned by
/// `GET /api/v1/vendor/products`. Only the fields the products screen
/// actually needs are kept — name, image, publish status and stock.
class VendorProduct {
  const VendorProduct({
    required this.id,
    required this.slug,
    required this.lockVersion,
    required this.nameTranslations,
    required this.imageUrl,
    required this.status,
    required this.stock,
    required this.inStock,
  });

  final int id;

  /// Identifies the product for the mutating endpoints, which are keyed by
  /// slug rather than id.
  final String slug;

  /// Optimistic-concurrency token the backend requires on every write —
  /// must be echoed back on the next status/stock update, and is refreshed
  /// from the response after each successful one.
  final int lockVersion;

  /// Locale-keyed product name, e.g. `{'ar': '...', 'en': '...'}`. The
  /// backend never flattens this to a single string, so resolving the
  /// display name for the active locale is left to the presentation layer.
  final Map<String, String> nameTranslations;

  final String? imageUrl;

  /// Publish lifecycle: `'draft' | 'published' | 'hidden'`.
  final String status;

  final int stock;

  /// Mirrors the backend's computed `in_stock` flag (`stock > 0`).
  final bool inStock;

  /// The products screen's "Available" / "Not Available" toggle reflects
  /// both signals a vendor can act on: the product must be published *and*
  /// in stock to actually be available to customers.
  bool get isAvailable => status == 'published' && inStock;

  factory VendorProduct.fromJson(Map<String, dynamic> json) {
    final stock = _stock(json['stock']);

    return VendorProduct(
      id: _id(json['id']),
      slug: json['slug'] is String ? json['slug'] as String : '',
      lockVersion: _lockVersion(json['lock_version']),
      nameTranslations: _nameTranslations(json['name']),
      imageUrl: _imageUrl(json['primary_image']),
      status: json['status'] is String ? json['status'] as String : 'draft',
      stock: stock,
      inStock: json['in_stock'] is bool ? json['in_stock'] as bool : stock > 0,
    );
  }

  VendorProduct copyWith({String? status, int? lockVersion}) {
    return VendorProduct(
      id: id,
      slug: slug,
      lockVersion: lockVersion ?? this.lockVersion,
      nameTranslations: nameTranslations,
      imageUrl: imageUrl,
      status: status ?? this.status,
      stock: stock,
      inStock: inStock,
    );
  }

  /// Resolves the display name for [languageCode], falling back to whichever
  /// translation is present when that locale wasn't provided.
  String localizedName(String languageCode) {
    final translation = nameTranslations[languageCode];
    if (translation != null && translation.isNotEmpty) {
      return translation;
    }
    return nameTranslations.values.firstWhere(
      (value) => value.isNotEmpty,
      orElse: () => '',
    );
  }

  static int _id(Object? rawId) {
    if (rawId is int) return rawId;
    return int.tryParse('$rawId') ?? 0;
  }

  static int _lockVersion(Object? rawLockVersion) {
    if (rawLockVersion is int) return rawLockVersion;
    return int.tryParse('$rawLockVersion') ?? 0;
  }

  static int _stock(Object? rawStock) {
    if (rawStock is int) return rawStock;
    return int.tryParse('$rawStock') ?? 0;
  }

  static Map<String, String> _nameTranslations(Object? rawName) {
    if (rawName is Map) {
      return rawName.map(
        (key, value) => MapEntry('$key', value is String ? value : '$value'),
      );
    }
    if (rawName is String) {
      return {'en': rawName};
    }
    return const {};
  }

  static String? _imageUrl(Object? rawPrimaryImage) {
    if (rawPrimaryImage is Map) {
      final url = rawPrimaryImage['download_url'];
      return url is String && url.isNotEmpty ? url : null;
    }
    return null;
  }
}
