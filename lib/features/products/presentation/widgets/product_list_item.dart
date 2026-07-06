import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import 'availability_toggle.dart';

/// Section: a single product row.
///
/// Shows the product image placeholder on the leading edge, the product name
/// (up to two lines) and the availability toggle stacked beneath it.
class ProductListItem extends StatelessWidget {
  const ProductListItem({
    super.key,
    required this.name,
    required this.isAvailable,
    required this.onAvailabilityChanged,
  });

  final String name;
  final bool isAvailable;
  final ValueChanged<bool> onAvailabilityChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image placeholder only — not redesigned per spec.
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              AppSvgIcons.productPlaceholderIcon,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CommonText(
                  name,
                  fontSize: 15,
                  weight: FontWeight.w500,
                  color: AppColors.neutral1200,
                  maxlines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                AvailabilityToggle(
                  isAvailable: isAvailable,
                  onChanged: onAvailabilityChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
