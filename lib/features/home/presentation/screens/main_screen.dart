import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/widgets/nav_bar.dart';
import 'package:nowdelivery_vendor_app/features/notifications/di/notifications_providers.dart';

import 'package:nowdelivery_vendor_app/features/more/presentation/screens/more_screen.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/screens/orders_screen.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/screens/products_screen.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final polling = ref.read(
        notificationsUnreadCounterServiceProvider.notifier,
      );
      polling.refresh();
      polling.startPolling();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final polling = ref.read(
      notificationsUnreadCounterServiceProvider.notifier,
    );
    switch (state) {
      case AppLifecycleState.resumed:
        if (mounted) {
          polling.startPolling();
          polling.refresh();
        }
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        polling.stopPolling();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
