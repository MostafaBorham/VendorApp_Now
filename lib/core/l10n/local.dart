import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/enums.dart';
import '../services/store_data.dart';

class AppLocalizationViewModel extends AsyncNotifier<AppLocalizationState> {
  @override
  FutureOr<AppLocalizationState> build() async {
    return await fetchLocale();
  }

  Future<AppLocalizationState> fetchLocale() async {
    String? currentLocal;

    try {
      currentLocal = await StoreData().currentLocal.timeout(
        const Duration(seconds: 2),
        onTimeout: () => null,
      );
    } catch (_) {
      currentLocal = null;
    }

    const supportedCodes = {'en', 'ar'};
    if (currentLocal == null || !supportedCodes.contains(currentLocal)) {
      currentLocal = null;
    }

    Locale? appLocale;
    AppLanguages? lang;
    bool isEnglish = false;
    bool isArabic = false;

    if (currentLocal != null) {
      appLocale = Locale(currentLocal);
      StoreData().setRunTimeCurrentLocal = currentLocal;
    } else {
      appLocale = const Locale('en');
      StoreData().setRunTimeCurrentLocal = 'en';
    }

    if (appLocale.languageCode == "en") {
      lang = AppLanguages.en;
      isEnglish = true;
      isArabic = false;
    } else {
      lang = AppLanguages.ar;
      isEnglish = false;
      isArabic = true;
    }

    return AppLocalizationState(
      appLocale: appLocale,
      lang: lang,
      isEnglishLangSelected: isEnglish,
      isArabicLangSelected: isArabic,
    );
  }

  Future<bool> changeLanguage(AppLanguages targetLang) async {
    final currentState = state.value;
    if (currentState == null || targetLang == currentState.lang) return false;

    Locale newLocale;
    bool isEnglish = false;
    bool isArabic = false;

    if (targetLang == AppLanguages.en) {
      newLocale = const Locale("en");
      isEnglish = true;
    } else {
      newLocale = const Locale("ar");
      isArabic = true;
    }

    StoreData().setRunTimeCurrentLocal = targetLang.name;
    try {
      await StoreData().storeCurrentLocal();
    } catch (_) {}

    state = AsyncData(
      AppLocalizationState(
        appLocale: newLocale,
        lang: targetLang,
        isEnglishLangSelected: isEnglish,
        isArabicLangSelected: isArabic,
      ),
    );

    return true;
  }
}

final appLocalizationProvider =
    AsyncNotifierProvider<AppLocalizationViewModel, AppLocalizationState>(() {
      return AppLocalizationViewModel();
    });

class AppLocalizationState {
  final Locale? appLocale;
  final AppLanguages? lang;
  final bool isEnglishLangSelected;
  final bool isArabicLangSelected;

  AppLocalizationState({
    this.appLocale,
    this.lang,
    this.isEnglishLangSelected = false,
    this.isArabicLangSelected = false,
  });

  AppLocalizationState copyWith({
    Locale? appLocale,
    AppLanguages? lang,
    bool? isEnglishLangSelected,
    bool? isArabicLangSelected,
  }) {
    return AppLocalizationState(
      appLocale: appLocale ?? this.appLocale,
      lang: lang ?? this.lang,
      isEnglishLangSelected:
          isEnglishLangSelected ?? this.isEnglishLangSelected,
      isArabicLangSelected: isArabicLangSelected ?? this.isArabicLangSelected,
    );
  }
}
