import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';
import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';

class LocalizedTextPayloadMapper {
  static LocalizedText fromMap(Map<String, dynamic>? json) {
    return LocalizedText(
      ar: coerceString(json?['ar']),
      en: coerceString(json?['en']),
      version: coerceInt(json?['version']),
      updatedAt: coerceDateTime(json?['updated_at']),
    );
  }

  static Map<String, dynamic> toMap(LocalizedText value) {
    return {
      'ar': value.ar,
      'en': value.en,
      'version': value.version,
      'updated_at': value.updatedAt?.toIso8601String(),
    };
  }
}
