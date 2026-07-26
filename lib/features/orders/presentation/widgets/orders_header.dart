import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

class OrdersHeader extends StatelessWidget {
  const OrdersHeader({
    super.key,
    required this.name,
    required this.subtitle,
    this.onNotificationsTap,
  });

  final String name;
  final String subtitle;
  final VoidCallback? onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.of(context).padding.top;

    return SizedBox(
      height: topInset + 96,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(AppSvgIcons.headerIcon2, fit: BoxFit.fill),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 6, 18, 14),
            child: Row(
              children: [
                const _AvatarPlaceholder(),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommonText(
                        subtitle,
                        fontSize: 13,
                        weight: FontWeight.w400,
                        color: AppColors.headerText,
                        maxlines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      CommonText(
                        name,
                        fontSize: 20,
                        weight: FontWeight.w700,
                        color: AppColors.white,
                        maxlines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _NotificationButton(onTap: onNotificationsTap),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  const _AvatarPlaceholder({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;

    return Container(
      width: 52,
      height: 52,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.neutral300,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.white, width: 2),
      ),
      child: url == null || url.isEmpty
          ? const Icon(Icons.person, size: 28, color: AppColors.neutral100)
          : CachedNetworkImage(
              imageUrl: url,
              cacheKey: url,
              fit: BoxFit.cover,
              memCacheWidth: (52 * MediaQuery.of(context).devicePixelRatio)
                  .round(),
              memCacheHeight: (52 * MediaQuery.of(context).devicePixelRatio)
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

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(top: 10, end: 2),
        child: SvgPicture.asset(AppSvgIcons.notificationsIcon),
      ),
    );
  }
}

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
  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 100,
      title: Row(
        crossAxisAlignment: .start,
        children: [
          _AvatarPlaceholder(imageUrl: logoUrl),
          Gap(12),
          Column(
            mainAxisSize: .min,
            crossAxisAlignment: .start,
            children: [
              CommonText(
                storeName,
                fontSize: 18,
                weight: FontWeight.w500,
                color: AppColors.neutral100,
              ),
              Gap(6),
              CommonText(
                name,
                fontSize: 18,
                weight: FontWeight.w500,
                color: AppColors.neutral100,
              ),
            ],
          ),
          Spacer(),
          _NotificationButton(onTap: () {}),
        ],
      ),
      centerTitle: false,
      flexibleSpace: SvgPicture.asset(
        AppSvgIcons.headerIcon2,
        fit: BoxFit.fill,
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(90);
}
