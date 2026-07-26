import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/route/app_navigation.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/route/router.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

import 'core/l10n/local.dart';

void main() {
  runZonedGuarded(
    () {
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        CrashReporter.recordError(
          details.exception,
          details.stack,
          reason: 'FlutterError.onError',
          fatal: true,
        );
      };

      PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
        CrashReporter.recordError(
          error,
          stack,
          reason: 'PlatformDispatcher.onError',
          fatal: true,
        );
        return true;
      };

      runApp(const NowDeliveryVendorApp());
    },
    (Object error, StackTrace stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'runZonedGuarded',
        fatal: true,
      );
    },
  );
}

class NowDeliveryVendorApp extends StatelessWidget {
  const NowDeliveryVendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(child: MyApp());
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizationAsync = ref.watch(appLocalizationProvider);

    return localizationAsync.when(
      data: (data) => MaterialApp(
        key: const ValueKey('app_root'),
        navigatorKey: rootNavigatorKey,
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        title: 'Now Delivery Vendor',
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        locale: data.appLocale,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.neutral100,
          fontFamily: "IBMPlexSansArabic",
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF229360)),
          useMaterial3: true,
        ),
        onGenerateRoute: AppRouter.onGenerate,
        initialRoute: AppRoutes.splashScreen,
      ),
      loading: () => MaterialApp(
        key: const ValueKey('app_loading'),
        navigatorKey: rootNavigatorKey,
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      error: (error, stack) => MaterialApp(
        key: const ValueKey('app_error'),
        navigatorKey: rootNavigatorKey,
        home: Scaffold(
          body: Center(child: Text('Error loading localization: $error')),
        ),
      ),
    );
  }
}
