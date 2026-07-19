import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'availability_toggle.dart';

const double _imageSize = 64;

/// Section: a single product row.
///
/// Shows the product image (falling back to the placeholder when there is
/// none, or it fails to load) on the leading edge, the product name (up to
/// two lines) and the availability toggle stacked beneath it.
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

  /// Sent as a Bearer token when fetching [imageUrl] so images belonging to
  /// not-yet-published products (visible only to their own vendor) still load.
  final String? authToken;
  final bool isAvailable;

  /// True while this product's availability write is in flight — dims the
  /// toggle and blocks further taps so a rapid double-tap can't fire a
  /// second, overlapping write.
  final bool isUpdating;
  final ValueChanged<bool> onAvailabilityChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Purely decorative — the product name text already conveys the
          // meaningful content, so this is excluded from the a11y tree
          // rather than announced as an unlabeled image.
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _buildImage(),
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

  Widget _buildImage() {
    final url = imageUrl;

    if (url == null || url.isEmpty) {
      return _placeholder();
    }

    return CachedNetworkImage(
      imageUrl: url,
      // The URL alone (not the auth header) identifies the image on disk —
      // download_url is stable per attachment, so the cache survives across
      // app restarts and repeated pull-to-refreshes without re-downloading.
      cacheKey: url,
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

  /// Shimmering placeholder shown while the image is downloading, so the
  /// row doesn't render as visually blank during the network round trip —
  /// the same Skeletonizer/Bone shimmer the whole-page loading skeleton
  /// uses (see `_ProductsSkeleton` in products_list.dart), just scoped to
  /// this one image and always enabled for as long as it's shown.
  Widget _shimmerPlaceholder() {
    return const Skeletonizer(
      child: Bone.square(size: _imageSize),
    );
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
