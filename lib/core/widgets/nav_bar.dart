import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:svg_flutter/svg.dart';

final bottomNavIndexProvider = StateProvider.autoDispose<int>((ref) => 0);

class HomeBottomNavigationBar extends ConsumerWidget {
  const HomeBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavIndexProvider);
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (value) => ref.read(bottomNavIndexProvider.notifier).state = value,
      backgroundColor: AppColors.white,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      unselectedLabelStyle: TextStyle(
        color: AppColors.neutral400,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      selectedItemColor: AppColors.primary500Main,
      selectedLabelStyle: TextStyle(
        color: AppColors.primary500Main,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      items: [
        BottomNavigationBarItem(
          icon: SvgPicture.asset("assets/icons/orders_unselected.svg"),
          activeIcon: SvgPicture.asset("assets/icons/orders_selected.svg"),
          label: context.translate.navRequests,
        ),
        BottomNavigationBarItem(
          icon: SvgPicture.asset("assets/icons/products_unselected.svg"),
          activeIcon: SvgPicture.asset("assets/icons/products_selected.svg"),
          label: context.translate.navProducts,
        ),
        BottomNavigationBarItem(
          icon: SvgPicture.asset("assets/icons/more_unselected.svg"),
          activeIcon: SvgPicture.asset("assets/icons/more_selected.svg"),
          label: context.translate.commonMore,
        ),
      ],
    );
  }
}
