import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/enums.dart';
import '../services/local_storage.dart';

const AppLanguages _defaultAppLanguage = AppLanguages.en;

AppLanguages _languageFromCode(String? code) {
  switch (code) {
    case 'ar':
      return AppLanguages.ar;
    case 'en':
      return AppLanguages.en;
    default:
      return _defaultAppLanguage;
  }
}

class AppLocalizationViewModel extends AsyncNotifier<AppLocalizationState> {
  final LocalStorageService _storage = LocalStorageService();

  @override
  FutureOr<AppLocalizationState> build() async {
    return await fetchLocale();
  }

  Future<AppLocalizationState> fetchLocale() async {
    String? currentLocal;

    try {
      currentLocal = await _storage.getCurrentLocal().timeout(
        const Duration(seconds: 2),
        onTimeout: () => null,
      );
    } catch (_) {
      currentLocal = null;
    }

    // No in-app choice yet -> follow the phone's language (falls back to the
    // default for any unsupported device locale, via _languageFromCode).
    return AppLocalizationState(
      lang: _languageFromCode(
        currentLocal ??
            WidgetsBinding.instance.platformDispatcher.locale.languageCode,
      ),
    );
  }

  Future<bool> changeLanguage(AppLanguages targetLang) async {
    final currentState = state.value;
    if (currentState == null || targetLang == currentState.lang) return false;

    try {
      await _storage.storeCurrentLocal(targetLang.name);
    } catch (_) {}

    state = AsyncData(AppLocalizationState(lang: targetLang));

    return true;
  }
}

final appLocalizationProvider =
    AsyncNotifierProvider<AppLocalizationViewModel, AppLocalizationState>(() {
      return AppLocalizationViewModel();
    });

class AppLocalizationState {
  const AppLocalizationState({required this.lang});

  final AppLanguages lang;

  Locale get appLocale => Locale(lang.name);
  String get languageCode => lang.name;
  bool get isEnglishLangSelected => lang == AppLanguages.en;
  bool get isArabicLangSelected => lang == AppLanguages.ar;
}
