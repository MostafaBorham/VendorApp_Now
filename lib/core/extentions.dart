import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';

extension Translate on BuildContext {
  AppLocalizations get translate =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}

extension ImageCacheSizing on BuildContext {
  /// Pixel dimension for decoding a cached image displayed at [logicalSize]
  /// logical pixels, scaled by this device's pixel ratio. Feed the result to
  /// `memCacheWidth`/`memCacheHeight` so full-resolution photos aren't decoded
  /// into memory just to render a small thumbnail.
  int cachePixels(num logicalSize) =>
      (logicalSize * MediaQuery.of(this).devicePixelRatio).round();
}
