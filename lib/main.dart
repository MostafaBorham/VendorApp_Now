import 'package:flutter/material.dart';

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
      home: const LoginScreen(),
    );
  }
}
