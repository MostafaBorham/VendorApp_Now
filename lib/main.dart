import 'package:device_preview_plus/device_preview_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/route/router.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

void main() {
  runApp(DevicePreview(builder: (context) => NowDeliveryVendorApp()));
}

class NowDeliveryVendorApp extends StatelessWidget {
  const NowDeliveryVendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'Now Delivery Vendor',
        useInheritedMediaQuery: true,
        locale: DevicePreview.locale(context),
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
    );
  }
}
