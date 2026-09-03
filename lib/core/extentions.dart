import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';

extension Translate on BuildContext {
  AppLocalizations get translate =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}

extension LocalizedTranslations on BuildContext {
  /// Resolves a `{languageCode: value}` translations map (e.g. the backend's
  /// `name_translations`) to a display string for the current locale.
  ///
  /// Falls back to the first non-empty translation when the active locale has
  /// no entry, and to [fallback] when the map is null/empty.
  String localizedName(Map<String, String>? translations, {String fallback = ''}) {
    if (translations == null || translations.isEmpty) {
      return fallback;
    }

    final languageCode = Localizations.localeOf(this).languageCode;
    final match = translations[languageCode];
    if (match != null && match.isNotEmpty) {
      return match;
    }

    for (final value in translations.values) {
      if (value.isNotEmpty) {
        return value;
      }
    }

    return fallback;
  }
}

extension ImageCacheSizing on BuildContext {
  /// Pixel dimension for decoding a cached image displayed at [logicalSize]
  /// logical pixels, scaled by this device's pixel ratio. Feed the result to
  /// `memCacheWidth`/`memCacheHeight` so full-resolution photos aren't decoded
  /// into memory just to render a small thumbnail.
  int cachePixels(num logicalSize) =>
      (logicalSize * MediaQuery.of(this).devicePixelRatio).round();
}
