import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/nav_bar.dart';

import 'package:nowdelivery_vendor_app/features/auth/presentation/viewmodels/vendor_profile_provider.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_body.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_header.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendor = ref
        .watch(vendorProfileProvider)
        .when(
          data: (session) => session,
          loading: () => null,
          // A load failure renders identically to "still loading" (blank
          // header) rather than a distinguishable error state — at minimum,
          // make the failure observable instead of silently discarding it.
          error: (error, stack) {
            CrashReporter.recordError(
              error,
              stack,
              reason: 'OrdersScreen: vendorProfileProvider failed',
            );
            return null;
          },
        );

    return Scaffold(
      appBar: CommonAppBar2(
        name: vendor?.ownerName ?? '',
        storeName: vendor?.storeName ?? '',
        logoUrl: vendor?.logoUrl,
      ),
      backgroundColor: AppColors.neutral100,
      bottomNavigationBar: const HomeBottomNavigationBar(),
      body: OrdersBody(initialIsOpen: vendor?.isOpen),
    );
  }
}
