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

class OrderDetailLineItem extends StatelessWidget {
  const OrderDetailLineItem({super.key, required this.item, this.authToken});

  final OrderLineItem item;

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
                    context.translate.orderQuantityLabel(
                      item.quantity.toString(),
                    ),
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

    // Without memCacheWidth/Height, a full-resolution product photo is
    // decoded into memory just to render this 60x60 thumbnail — real OOM
    // risk on low-end devices for an order with many line items.
    final cacheDimension =
        (_imageSize * MediaQuery.of(context).devicePixelRatio).round();

    return CachedNetworkImage(
      imageUrl: imageUrl,
      cacheKey: imageUrl,
      width: _imageSize,
      height: _imageSize,
      memCacheWidth: cacheDimension,
      memCacheHeight: cacheDimension,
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
