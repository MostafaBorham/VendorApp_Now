import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'package:nowdelivery_vendor_app/core/widgets/availability_toggle.dart';

const double _imageSize = 64;

class ProductListItem extends StatelessWidget {
  const ProductListItem({
    super.key,
    required this.name,
    this.imageUrl,
    this.authToken,
    required this.isAvailable,
    this.isUpdating = false,
    required this.onAvailabilityChanged,
  });

  final String name;
  final String? imageUrl;

  final String? authToken;
  final bool isAvailable;

  final bool isUpdating;
  final ValueChanged<bool> onAvailabilityChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _buildImage(context),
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
                AnimatedOpacity(
                  opacity: isUpdating ? 0.5 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: IgnorePointer(
                    ignoring: isUpdating,
                    child: AvailabilityToggle(
                      isAvailable: isAvailable,
                      onChanged: onAvailabilityChanged,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final url = imageUrl;

    if (url == null || url.isEmpty) {
      return _placeholder();
    }

    // Without memCacheWidth/Height, a full-resolution vendor photo is
    // decoded into memory for every row just to render this 64x64
    // thumbnail — real OOM risk scrolling a catalog of a few hundred
    // products on a low-end device.
    final cacheDimension = context.cachePixels(_imageSize);

    return CachedNetworkImage(
      imageUrl: url,
      cacheKey: url,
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
