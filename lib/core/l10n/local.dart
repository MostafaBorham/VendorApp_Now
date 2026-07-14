import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/enums.dart';
import '../services/store_data.dart';

// تأكد من تغيير النوع هنا إلى كلاس الـ State الجديد
class AppLocalizationViewModel extends AsyncNotifier<AppLocalizationState> {
  @override
  FutureOr<AppLocalizationState> build() async {
    // جلب البيانات لمرة واحدة فقط عند تشغيل التطبيق واقلاع الـ Provider
    return await fetchLocale();
  }

  Future<AppLocalizationState> fetchLocale() async {
    String? currentLocal;

    // Reading local storage can fail (corrupt store, platform channel error).
    // Never let that block app boot — fall back to the default locale instead.
    try {
      currentLocal = await StoreData().currentLocal;
    } catch (_) {
      currentLocal = null;
    }

    // Only accept a stored value we actually support; anything else falls back.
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
      // إعداد افتراضي في حال لم توجد لغة مخزنة (مثلاً العربية)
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

    // نُرجع كائن الـ State الجديد لتقوم الـ build بوضعه في الـ state تلقائياً
    return AppLocalizationState(
      appLocale: appLocale,
      lang: lang,
      isEnglishLangSelected: isEnglish,
      isArabicLangSelected: isArabic,
    );
  }

  Future<bool> changeLanguage(AppLanguages targetLang) async {
    // نتحقق من الحالة الحالية المخزنة في الـ state الخاص بـ Riverpod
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

    // حفظ البيانات في الـ Storage
    // Persisting is best-effort: if it fails we still switch the live locale
    // so the user sees the change; it just won't survive a restart.
    StoreData().setRunTimeCurrentLocal = targetLang.name;
    try {
      await StoreData().storeCurrentLocal();
    } catch (_) {
      // Ignore persistence failures — the in-memory switch below still applies.
    }

    // تحديث الـ state الخاص بـ Riverpod بالقيم الجديدة (هذا سيحدث الـ UI تلقائياً فوراً!)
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

  void changeLangToArabic() {
    state = AsyncData(
      state.requireValue.copyWith(
        isArabicLangSelected: true,
        isEnglishLangSelected: false,
        lang: .ar,
      ),
    );
  }

  void changeLangToEnglish() {
    state = AsyncData(
      state.requireValue.copyWith(
        isArabicLangSelected: false,
        isEnglishLangSelected: true,
        lang: .en,
      ),
    );
  }
}

// تعريف الـ Provider (قم بتعديله بحسب طريقتك سواء يدوي أو Generator)
final appLocalizationProvider =
    AsyncNotifierProvider<AppLocalizationViewModel, AppLocalizationState>(() {
      return AppLocalizationViewModel();
    });

// كلاس يمثل حالة اللغة الحالية في التطبيق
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

  // دالة لتسهيل تعديل الحالة (Copy With)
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

class ChangeLanguageBottomSheetState extends Notifier<AppLanguages?> {
  @override
  AppLanguages? build() {
    return null;
  }

  void changeLangToArabic() {
    state = AppLanguages.ar;
  }

  void changeLangToEnglish() {
    state = AppLanguages.en;
  }
}

final changeLanguageBottomSheetState =
    NotifierProvider.autoDispose<ChangeLanguageBottomSheetState, AppLanguages?>(
      ChangeLanguageBottomSheetState.new,
    );
