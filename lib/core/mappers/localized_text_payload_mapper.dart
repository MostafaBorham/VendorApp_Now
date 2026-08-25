import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';
import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';
import 'package:nowdelivery_vendor_app/core/models/localized_text_style.dart';

class LocalizedTextPayloadMapper {
  static LocalizedText fromMap(Map<String, dynamic>? json) {
    final style = json?['style'];
    final styleAr = style is Map<String, dynamic> ? style['ar'] : null;
    final styleEn = style is Map<String, dynamic> ? style['en'] : null;

    return LocalizedText(
      ar: coerceString(json?['ar']),
      en: coerceString(json?['en']),
      version: coerceInt(json?['version']),
      updatedAt: coerceDateTime(json?['updated_at']),
      styleAr: LocalizedTextStyle.fromMap(
        styleAr is Map<String, dynamic> ? styleAr : null,
      ),
      styleEn: LocalizedTextStyle.fromMap(
        styleEn is Map<String, dynamic> ? styleEn : null,
      ),
    );
  }

  static Map<String, dynamic> toMap(LocalizedText value) {
    return {
      'ar': value.ar,
      'en': value.en,
      'version': value.version,
      'updated_at': value.updatedAt?.toIso8601String(),
      'style': {'ar': value.styleAr.toMap(), 'en': value.styleEn.toMap()},
    };
  }
}
