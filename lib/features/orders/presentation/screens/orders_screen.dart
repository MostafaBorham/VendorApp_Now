import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/nav_bar.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/controllers/vendor_profile_provider.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_body.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_header.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key, this.isVisible = true});

  final bool isVisible;

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(vendorProfileProvider, (previous, next) {
      if (next.hasError && previous?.hasError != true) {
        CrashReporter.recordError(
          next.error!,
          next.stackTrace,
          reason: 'OrdersScreen: vendorProfileProvider failed',
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vendorAsync = ref.watch(vendorProfileProvider);
    final vendor = vendorAsync.hasValue ? vendorAsync.value : null;

    return Scaffold(
      appBar: CommonAppBar2(
        name: vendor?.ownerName ?? '....',
        storeName: context.localizedName(vendor?.storeNameTranslations),
        logoUrl: vendor?.logoUrl,
      ),
      backgroundColor: AppColors.neutral100,
      bottomNavigationBar: const HomeBottomNavigationBar(),
      body: OrdersBody(
        isVisible: widget.isVisible,
        initialIsOpen: vendor?.isOpen,
        isStoreStatusLoading: vendorAsync.isLoading,
        onStoreStatusPersisted: () => ref.invalidate(vendorProfileProvider),
      ),
    );
  }
}
