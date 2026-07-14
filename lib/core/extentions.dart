import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';

extension Translate on BuildContext {
  /// Localized strings for the current context. Falls back to the app's
  /// default locale's strings instead of throwing when a [BuildContext]
  /// happens to sit outside a [Localizations] scope, so a missing scope
  /// degrades to English text rather than crashing the screen.
  AppLocalizations get translate =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
}
