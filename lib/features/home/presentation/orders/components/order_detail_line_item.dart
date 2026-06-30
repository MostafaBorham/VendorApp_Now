import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/home/presentation/products/components/availability_toggle.dart';

import 'order_model.dart';
import 'riyal_price.dart';

/// Section: a single product line on the order-details screen.
///
/// Shows the product image placeholder, name, spec lines, the quantity/price
/// row and the availability toggle. Availability is owned by the parent screen
/// and surfaced through [isAvailable] / [onAvailabilityChanged].
class OrderDetailLineItem extends StatelessWidget {
  const OrderDetailLineItem({
    super.key,
    required this.item,
    required this.isAvailable,
    required this.onAvailabilityChanged,
  });

  final OrderLineItem item;
  final bool? isAvailable;
  final ValueChanged<bool>? onAvailabilityChanged;

  @override
  Widget build(BuildContext context) {
    final bool discounted = item.oldPrice != null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product image placeholder only — not redesigned per spec.
        Image.asset(AppSvgIcons.productPlaceholderIcon, fit: BoxFit.cover),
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
              if (isAvailable != null) const Gap(14),
              if (isAvailable != null)
                AvailabilityToggle(
                  isAvailable: isAvailable!,
                  onChanged: onAvailabilityChanged!,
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
          item.oldPrice!,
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
