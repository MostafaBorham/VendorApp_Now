import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The languages the vendor app can switch between.
enum AppLanguage {
  arabic('العربية'),
  english('English');

  const AppLanguage(this.label);

  /// Human-readable name shown in the UI, written in its own script.
  final String label;
}

/// Holds the currently selected app language. English is the default.
class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => AppLanguage.english;

  void select(AppLanguage language) => state = language;
}

/// Exposes the selected [AppLanguage] and lets widgets switch it via
/// `ref.read(languageProvider.notifier).select(...)`.
final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(
  LanguageNotifier.new,
);
