import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/widgets/nav_bar.dart';

import 'package:nowdelivery_vendor_app/features/more/presentation/screens/more_screen.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/screens/products_screen.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavIndexProvider);
    return IndexedStack(
      index: currentIndex,
      children: [
        OrdersScreen(isVisible: currentIndex == 0),
        const ProductsScreen(),
        const MoreScreen(),
      ],
    );
  }
}
