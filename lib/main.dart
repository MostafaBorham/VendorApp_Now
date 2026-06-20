import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/route/router.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/pages/create_new_password_screen.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/pages/forgot_password_screen.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/pages/verification_screen.dart';

import 'features/auth/presentation/pages/login_screen.dart';

void main() {
  runApp(const NowDeliveryVendorApp());
}

class NowDeliveryVendorApp extends StatelessWidget {
  const NowDeliveryVendorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Now Delivery Vendor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF229360)),
        useMaterial3: true,
      ),
      onGenerateRoute: AppRouter.onGenerate,
      initialRoute: AppRoutes.splashScreen,
    );
  }
}
