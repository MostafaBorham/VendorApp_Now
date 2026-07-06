import 'package:device_preview_plus/device_preview_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/route/router.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

import 'core/l10n/local.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => const NowDeliveryVendorApp(),
    ),
  );
}

class NowDeliveryVendorApp extends StatelessWidget {
  const NowDeliveryVendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(child: MyApp());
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
        title: 'Now Delivery Vendor',
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        useInheritedMediaQuery: true,
        locale: data.appLocale,
        builder: DevicePreview.appBuilder,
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
      loading: () => const MaterialApp(
        key: ValueKey('app_loading'),
        home: Scaffold(
          body: Center(
            child:
                CircularProgressIndicator(), // مؤشر التحميل أثناء قراءة الملفات
          ),
        ),
      ),
      error: (error, stack) => MaterialApp(
        key: const ValueKey('app_error'),
        home: Scaffold(
          body: Center(child: Text('Error loading localization: $error')),
        ),
      ),
    );
  }
}
