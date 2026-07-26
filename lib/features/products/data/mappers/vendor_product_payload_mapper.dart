import '../../domain/models/vendor_product.dart';

class VendorProductPayloadMapper {
  static VendorProduct fromMap(Map<String, dynamic> json) {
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
