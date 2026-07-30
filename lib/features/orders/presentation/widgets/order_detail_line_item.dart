import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/presentation/messaging/failure_message_resolver.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:nowdelivery_vendor_app/features/orders/application/orders_providers.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/usecases/products_commands.dart';
import 'package:nowdelivery_vendor_app/features/products/application/products_providers.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/models/vendor_product.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/widgets/availability_toggle.dart';
import 'order_model.dart';
import 'riyal_price.dart';

const double _imageSize = 60;

class OrderDetailLineItem extends ConsumerWidget {
  const OrderDetailLineItem({
    super.key,
    required this.item,
    this.showAvailability = false,
  });

  final OrderLineItem item;

  /// Only the new-order flow lets the vendor flip a product's availability
  /// while reviewing the request.
  final bool showAvailability;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool discounted = item.oldPrice != null;
    final imageHeaders = ref.watch(orderImageHeadersProvider).asData?.value;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _ItemImage(url: item.imageUrl, httpHeaders: imageHeaders),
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
              if (showAvailability && item.product != null)
                _ItemAvailability(product: item.product!),
            ],
          ),
        ),
      ],
    );
  }
}

class _ItemAvailability extends ConsumerStatefulWidget {
  const _ItemAvailability({required this.product});

  final VendorProduct product;

  @override
  ConsumerState<_ItemAvailability> createState() => _ItemAvailabilityState();
}

class _ItemAvailabilityState extends ConsumerState<_ItemAvailability> {
  late VendorProduct _product = widget.product;
  bool _isUpdating = false;

  Future<void> _setAvailable(bool value) async {
    if (_isUpdating) return;

    if (_product.slug.isEmpty) {
      AppToast.showError(
        context,
        context.translate.productAvailabilityUpdateError,
      );
      return;
    }

    setState(() => _isUpdating = true);

    final result = await ref.read(setProductAvailabilityUseCaseProvider)(
      SetProductAvailabilityCommand(
        slug: _product.slug,
        lockVersion: _product.lockVersion,
        isAvailable: value,
      ),
    );
    if (!mounted) return;

    final updated = result.dataOrNull;
    setState(() {
      _isUpdating = false;
      if (updated != null) _product = updated;
    });

    if (updated != null) return;

    AppToast.showError(
      context,
      resolveFailureMessage(
        result.failureOrNull,
        FailureMessageSet(
          genericMessage: context.translate.productAvailabilityUpdateError,
          networkMessage: context.translate.orderActionErrorMessageNetwork,
          conflictMessage: context.translate.productAvailabilityConflictError,
          preferBackendMessage: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _isUpdating ? 0.5 : 1,
      duration: const Duration(milliseconds: 150),
      child: IgnorePointer(
        ignoring: _isUpdating,
        // ponytail: no optimistic flip — the pill only moves once the server
        // confirms. Add optimistic + rollback if the latency shows.
        child: AvailabilityToggle(
          isAvailable: _product.status == 'published',
          onChanged: _setAvailable,
        ),
      ),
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
  const _ItemImage({required this.url, required this.httpHeaders});

  final String? url;
  final Map<String, String>? httpHeaders;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;

    if (imageUrl == null || imageUrl.isEmpty) {
      return _placeholder();
    }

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
      httpHeaders: httpHeaders,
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
