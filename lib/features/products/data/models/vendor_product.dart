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

  final String slug;

  final int lockVersion;

  final Map<String, String> nameTranslations;

  final String? imageUrl;

  final String status;

  final int stock;

  final bool inStock;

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
