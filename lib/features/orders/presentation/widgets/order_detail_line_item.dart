import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'order_model.dart';
import 'riyal_price.dart';

const double _imageSize = 60;

/// Section: a single product line on the order-details screen.
///
/// Shows the product's real primary image (falling back to a placeholder
/// when it has none, or it fails to load), name, spec lines and the
/// quantity/price row.
class OrderDetailLineItem extends StatelessWidget {
  const OrderDetailLineItem({super.key, required this.item, this.authToken});

  final OrderLineItem item;

  /// Sent as a Bearer token when fetching [OrderLineItem.imageUrl] — mirrors
  /// [ProductListItem]'s reasoning: an approved, published product's image is
  /// publicly downloadable, but the token keeps this working for a product
  /// that has since been unpublished or made vendor-only-visible.
  final String? authToken;

  @override
  Widget build(BuildContext context) {
    final bool discounted = item.oldPrice != null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _ItemImage(url: item.imageUrl, authToken: authToken),
          ),
        ),
        const Gap(14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonText(
                item.name,
                fontSize: 14,
                weight: FontWeight.w500,
                color: AppColors.neutral1200,
                maxlines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              for (final spec in item.specs) ...[
                const Gap(12),
                CommonText(
                  spec,
                  fontSize: 16,
                  weight: FontWeight.w400,
                  color: AppColors.neutral1000,
                ),
              ],
              const Gap(12),
              Row(
                children: [
                  CommonText(
                    context.translate.orderQuantityLabel(item.quantity),
                    fontSize: 15,
                    weight: FontWeight.w500,
                    color: AppColors.neutral1000,
                  ),
                  const Spacer(),
                  _Price(item: item, discounted: discounted),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The line's price: a plain figure, or — when discounted — a red current
/// price beside the struck-through original.
class _Price extends StatelessWidget {
  const _Price({required this.item, required this.discounted});

  final OrderLineItem item;
  final bool discounted;

  static final NumberFormat _oldPriceFormat = NumberFormat('#,##0.##');

  @override
  Widget build(BuildContext context) {
    if (!discounted) {
      return RiyalPrice(amount: item.price, weight: FontWeight.w700);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RiyalPrice(
          amount: item.price,
          color: AppColors.notAvailColor,
          weight: FontWeight.w700,
          tintSymbol: true,
        ),
        const Gap(8),
        Text(
          _oldPriceFormat.format(item.oldPrice!),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.neutral400,
            decoration: TextDecoration.lineThrough,
            decorationColor: AppColors.neutral400,
          ),
        ),
      ],
    );
  }
}

/// The line item's leading image: the real product photo when [url] is set,
/// falling back to the placeholder icon while it has none or fails to load.
class _ItemImage extends StatelessWidget {
  const _ItemImage({required this.url, required this.authToken});

  final String? url;
  final String? authToken;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;

    if (imageUrl == null || imageUrl.isEmpty) {
      return _placeholder();
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      // The URL alone (not the auth header) identifies the image on disk —
      // download_url is stable per attachment, so the cache survives across
      // app restarts and repeated pull-to-refreshes without re-downloading.
      cacheKey: imageUrl,
      width: _imageSize,
      height: _imageSize,
      fit: BoxFit.cover,
      httpHeaders: authToken != null && authToken!.isNotEmpty
          ? {'Authorization': 'Bearer $authToken'}
          : null,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (context, url) => _shimmerPlaceholder(),
      errorWidget: (context, url, error) => _placeholder(),
    );
  }

  Widget _shimmerPlaceholder() {
    return const Skeletonizer(child: Bone.square(size: _imageSize));
  }

  Widget _placeholder() {
    return Image.asset(
      AppSvgIcons.productPlaceholderIcon,
      width: _imageSize,
      height: _imageSize,
      fit: BoxFit.cover,
    );
  }
}
