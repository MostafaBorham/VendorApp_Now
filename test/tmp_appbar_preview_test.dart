import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_header.dart';

void main() {
  Future<void> shot(
    WidgetTester tester,
    String name,
    Locale locale, {
    required bool home,
    required bool pushed,
  }) async {
    tester.view.physicalSize = const Size(390, 200);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 47);
    addTearDown(tester.view.reset);

    final navKey = GlobalKey<NavigatorState>();
    final Widget screen = Scaffold(
      appBar: home
          ? const CommonAppBar2(name: 'أحمد حسام', storeName: 'اكسترا')
          : const CommonAppBarWithBackButton(title: 'الملف الشخصي'),
      body: const SizedBox.shrink(),
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: pushed ? const SizedBox.shrink() : screen,
        navigatorKey: navKey,
      ),
    );
    if (pushed) {
      navKey.currentState!.push(MaterialPageRoute(builder: (_) => screen));
    }
    await tester.pumpAndSettle();
    await expectLater(find.byType(Scaffold), matchesGoldenFile('tmp/$name.png'));
  }

  testWidgets('ar home', (t) => shot(t, 'ar_home', const Locale('ar'), home: true, pushed: false));
  testWidgets('en home', (t) => shot(t, 'en_home', const Locale('en'), home: true, pushed: false));
  testWidgets('ar back', (t) => shot(t, 'ar_back', const Locale('ar'), home: false, pushed: true));
  testWidgets('en back', (t) => shot(t, 'en_back', const Locale('en'), home: false, pushed: true));
  testWidgets('ar tab', (t) => shot(t, 'ar_tab', const Locale('ar'), home: false, pushed: false));

  Future<void> authShot(WidgetTester tester, String name, Locale locale) async {
    tester.view.physicalSize = const Size(390, 200);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 47);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: AppAuthScaffold(body: const SizedBox.shrink()),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byType(Scaffold), matchesGoldenFile('tmp/$name.png'));
  }

  testWidgets('ar auth', (t) => authShot(t, 'ar_auth', const Locale('ar')));
  testWidgets('en auth', (t) => authShot(t, 'en_auth', const Locale('en')));
}
