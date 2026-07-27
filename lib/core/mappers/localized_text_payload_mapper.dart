import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';

class LocalizedTextPayloadMapper {
  static LocalizedText fromMap(Map<String, dynamic>? json) {
    final rawAr = json?['ar'];
    final rawEn = json?['en'];
    return LocalizedText(
      ar: rawAr is String ? rawAr : '',
      en: rawEn is String ? rawEn : '',
      version: _toInt(json?['version']),
      updatedAt: _toDateTime(json?['updated_at']),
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

  static int _toInt(Object? raw) {
    if (raw is int) return raw;
    return int.tryParse('$raw') ?? 0;
  }

  static DateTime? _toDateTime(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}
