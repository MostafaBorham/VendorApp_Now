import 'package:flutter/widgets.dart';

/// A single localized text block in the app's supported languages.
class LocalizedText {
  const LocalizedText({
    required this.ar,
    required this.en,
    this.version = 0,
    this.updatedAt,
  });

  final String ar;
  final String en;
  final int version;
  final DateTime? updatedAt;

  String forLocale(Locale locale) => locale.languageCode == 'ar' ? ar : en;
}
