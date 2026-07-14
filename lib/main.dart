import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/route/router.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

import 'core/l10n/local.dart';

/// Attached to the app's [MaterialApp] so [SessionExpiryBus] can force a
/// navigation from outside the widget tree (no BuildContext available).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const NowDeliveryVendorApp());
}

class NowDeliveryVendorApp extends StatelessWidget {
  const NowDeliveryVendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(child: _SessionExpiryListener(child: MyApp()));
  }
}

/// Forces a hard redirect to the login screen whenever [SessionExpiryBus]
/// fires, regardless of which screen or repository call triggered it.
class _SessionExpiryListener extends StatefulWidget {
  const _SessionExpiryListener({required this.child});

  final Widget child;

  @override
  State<_SessionExpiryListener> createState() => _SessionExpiryListenerState();
}

class _SessionExpiryListenerState extends State<_SessionExpiryListener> {
  @override
  void initState() {
    super.initState();
    SessionExpiryBus.ticks.addListener(_onSessionExpired);
  }

  void _onSessionExpired() {
    rootNavigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.loginScreen,
      (route) => false,
    );
  }

  @override
  void dispose() {
    SessionExpiryBus.ticks.removeListener(_onSessionExpired);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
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
        title: 'Now Delivery Vendor',
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        useInheritedMediaQuery: true,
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
      loading: () => const MaterialApp(
        key: ValueKey('app_loading'),
        home: Scaffold(
          body: Center(
            child:
                CircularProgressIndicator(),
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
