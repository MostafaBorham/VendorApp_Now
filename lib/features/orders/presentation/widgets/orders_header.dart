import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_header_background.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../coordinators/orders_flow_coordinator.dart';

/// App bar for the home/orders screen: store logo and names on the start edge,
/// notifications on the end edge, and the watermark behind them on the end edge
/// (left in Arabic, right in English).
class CommonAppBar2 extends StatelessWidget implements PreferredSizeWidget {
  const CommonAppBar2({
    super.key,
    required this.name,
    required this.storeName,
    this.logoUrl,
  });

  final String storeName;
  final String name;
  final String? logoUrl;

  static const double _toolbarHeight = 78;
  static const OrdersFlowCoordinator _flowCoordinator = OrdersFlowCoordinator(
    navigator: AppNavigator(),
  );

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: _toolbarHeight,
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 0,
      flexibleSpace: const AppHeaderBackground(logoAtStart: false),
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            _StoreLogo(imageUrl: logoUrl),
            const Gap(12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CommonText(
                    storeName,
                    fontSize: 14,
                    weight: FontWeight.w500,
                    color: AppColors.neutral100,
                    maxlines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Gap(6),
                  CommonText(
                    name,
                    fontSize: 18,
                    weight: FontWeight.w700,
                    color: AppColors.neutral100,
                    maxlines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Gap(12),
            InkWell(
              onTap: () => _flowCoordinator.openNotifications(context),
              customBorder: const CircleBorder(),
              // The asset bakes in its own white circle.
              child: SvgPicture.asset(
                AppSvgIcons.notificationsIcon,
                width: 50,
                height: 50,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(_toolbarHeight);
}

class _StoreLogo extends StatelessWidget {
  const _StoreLogo({this.imageUrl});

  static const double _size = 54;

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;

    return Container(
      width: _size,
      height: _size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.neutral300,
        borderRadius: BorderRadius.circular(4),
      ),
      child: url == null || url.isEmpty
          ? const Icon(Icons.person, size: 28, color: AppColors.neutral100)
          : CachedNetworkImage(
              imageUrl: url,
              cacheKey: url,
              fit: BoxFit.cover,
              memCacheWidth: (_size * MediaQuery.of(context).devicePixelRatio)
                  .round(),
              memCacheHeight: (_size * MediaQuery.of(context).devicePixelRatio)
                  .round(),
              fadeInDuration: const Duration(milliseconds: 150),
              placeholder: (_, _) => const Icon(
                Icons.person,
                size: 28,
                color: AppColors.neutral100,
              ),
              errorWidget: (_, _, _) => const Icon(
                Icons.person,
                size: 28,
                color: AppColors.neutral100,
              ),
            ),
    );
  }
}
