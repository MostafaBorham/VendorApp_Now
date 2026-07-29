import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// One notification exactly as the design renders it. The fields mirror the
/// card's slots, not an API payload — there is no notifications endpoint yet.
class NotificationItem {
  const NotificationItem({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.timeLabel,
    this.iconAsset,
    this.iconBackground,
    this.isUnread = true,
  });

  final String title;
  final String body;
  final String actionLabel;
  final String timeLabel;

  /// Glyph on the round tile. Null falls back to the design's other variant:
  /// the store logo in a bordered circle.
  final String? iconAsset;
  final Color? iconBackground;
  final bool isUnread;
}

/// A notification row: unread dot and title, the message, then the action link
/// and timestamp, with a tinted glyph tile on the end edge.
class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key, required this.item, this.onTap});

  final NotificationItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.neutral200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CommonText(
                          item.title,
                          fontSize: 16,
                          weight: FontWeight.w600,
                          color: AppColors.neutral1000,
                          maxlines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(8),
                      // Kept in the layout when read so every title lines up.
                      Opacity(
                        opacity: item.isUnread ? 1 : 0,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  CommonText(
                    item.body,
                    fontSize: 14,
                    weight: FontWeight.w400,
                    color: AppColors.neutral700,
                  ),
                  const Gap(8),
                  Row(
                    children: [
                      Expanded(
                        child: CommonText(
                          item.timeLabel,
                          fontSize: 14,
                          weight: FontWeight.w400,
                          color: AppColors.neutral700,
                          maxlines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Gap(12),
                      CommonText(
                        item.actionLabel,
                        fontSize: 14,
                        weight: FontWeight.w500,
                        color: AppColors.accentPurple,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Gap(12),
            _NotificationGlyph(
              asset: item.iconAsset,
              background: item.iconBackground,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationGlyph extends StatelessWidget {
  const _NotificationGlyph({this.asset, this.background});

  static const double _size = 44;

  final String? asset;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final glyph = asset;
    if (glyph == null) {
      // Bakes in its own bordered circle, so it needs no tile behind it.
      return SvgPicture.asset(
        AppSvgIcons.brandIcon,
        width: _size,
        height: _size,
      );
    }

    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Center(
        child: SvgPicture.asset(
          glyph,
          width: 20,
          height: 20,
          // Only the scooter is mirrored in the design, so it drives instead
          // of facing backwards; the rest are drawn the way they ship.
          matchTextDirection: glyph == AppSvgIcons.notificationDeliveryIcon,
        ),
      ),
    );
  }
}
