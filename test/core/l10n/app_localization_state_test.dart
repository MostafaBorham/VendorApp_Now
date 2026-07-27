import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/constants/enums.dart';
import 'package:nowdelivery_vendor_app/core/l10n/local.dart';

void main() {
  group('AppLocalizationState', () {
    test('derives Arabic locale and selection flags from lang', () {
      const state = AppLocalizationState(lang: AppLanguages.ar);

      expect(state.languageCode, 'ar');
      expect(state.appLocale, const Locale('ar'));
      expect(state.isArabicLangSelected, isTrue);
      expect(state.isEnglishLangSelected, isFalse);
    });

    test('derives English locale and selection flags from lang', () {
      const state = AppLocalizationState(lang: AppLanguages.en);

      expect(state.languageCode, 'en');
      expect(state.appLocale, const Locale('en'));
      expect(state.isEnglishLangSelected, isTrue);
      expect(state.isArabicLangSelected, isFalse);
    });
  });
}
