import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/notifications/di/notifications_providers.dart';
import 'package:svg_flutter/svg.dart';

final bottomNavIndexProvider = StateProvider.autoDispose<int>((ref) => 0);

class HomeBottomNavigationBar extends ConsumerWidget {
  const HomeBottomNavigationBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavIndexProvider);
    final unreadCount = ref.watch(notificationsUnreadCounterServiceProvider);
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
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              SvgPicture.asset("assets/icons/more_unselected.svg"),
              if (unreadCount > 0)
                Positioned(
                  right: -6,
                  top: -4,
                  child: _NavBadge(count: unreadCount),
                ),
            ],
          ),
          activeIcon: Stack(
            clipBehavior: Clip.none,
            children: [
              SvgPicture.asset("assets/icons/more_selected.svg"),
              if (unreadCount > 0)
                Positioned(
                  right: -6,
                  top: -4,
                  child: _NavBadge(count: unreadCount),
                ),
            ],
          ),
          label: context.translate.commonMore,
        ),
      ],
    );
  }
}

class _NavBadge extends StatelessWidget {
  const _NavBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.danger,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.white, width: 1.5),
      ),
      alignment: Alignment.center,
      child: CommonText(
        label,
        color: AppColors.white,
        fontSize: 10,
        weight: FontWeight.w700,
      ),
    );
  }
}
