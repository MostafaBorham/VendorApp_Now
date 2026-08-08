import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';

import '../../domain/entities/vendor_product.dart';

class VendorProductPayloadMapper {
  static VendorProduct fromMap(Map<String, dynamic> json) {
    final stock = coerceInt(json['stock']);

    return VendorProduct(
      id: coerceInt(json['id']),
      slug: coerceString(json['slug']),
      lockVersion: coerceInt(json['lock_version']),
      nameTranslations: _nameTranslations(json['name']),
      imageUrl: _imageUrl(json['primary_image']),
      status: coerceString(json['status'], fallback: 'draft'),
      stock: stock,
      inStock: json['in_stock'] is bool ? json['in_stock'] as bool : stock > 0,
    );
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
