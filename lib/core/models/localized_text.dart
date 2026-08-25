import 'package:flutter/widgets.dart';

import 'localized_text_style.dart';

/// A single localized text block in the app's supported languages.
class LocalizedText {
  const LocalizedText({
    required this.ar,
    required this.en,
    this.version = 0,
    this.updatedAt,
    this.styleAr = const LocalizedTextStyle(),
    this.styleEn = const LocalizedTextStyle(),
  });

  final String ar;
  final String en;
  final int version;
  final DateTime? updatedAt;
  final LocalizedTextStyle styleAr;
  final LocalizedTextStyle styleEn;

  String forLocale(Locale locale) => locale.languageCode == 'ar' ? ar : en;

  LocalizedTextStyle styleForLocale(Locale locale) =>
      locale.languageCode == 'ar' ? styleAr : styleEn;
}
