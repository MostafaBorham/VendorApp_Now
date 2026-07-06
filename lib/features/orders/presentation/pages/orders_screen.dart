import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/nav_bar.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_body.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_header.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: CommonAppBar2(name: 'Abdulaziz Al-Asiri', storeName: 'Extra'),
      backgroundColor: AppColors.neutral100,
      bottomNavigationBar: HomeBottomNavigationBar(),
      body: OrdersBody(),
    );
  }
}
