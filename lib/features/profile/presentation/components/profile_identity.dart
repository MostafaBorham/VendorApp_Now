import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// Section: the profile identity header shared by the view and edit screens.
///
/// Renders the round avatar (with a white ring so it pops over the hairline
/// divider) overlapping the top of a bordered container that holds the user's
/// name and the screen's [child] (the info card on the view screen, the form on
/// the edit screen). Pass [showCameraButton] to add the green camera badge used
/// on the edit screen.
class ProfileIdentity extends StatelessWidget {
  const ProfileIdentity({
    super.key,
    required this.name,
    required this.child,
    this.showCameraButton = false,
    this.onPickPhoto,
    this.photoUrl,
    this.isUploadingPhoto = false,
  });

  final String name;
  final Widget child;
  final bool showCameraButton;
  final VoidCallback? onPickPhoto;

  /// The vendor's actual logo, when one has been uploaded — falls back to
  /// the placeholder icon when null/empty or if it fails to load.
  final String? photoUrl;

  /// Shows a spinner over the avatar while a picked photo is uploading.
  final bool isUploadingPhoto;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        // Bordered content area pushed down so its top divider sits behind the
        // avatar's middle. The white ring on the avatar hides the crossing line.
        Container(
          margin: const EdgeInsets.only(top: 40),
          width: double.infinity,
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.primaryAlpha10)),
          ),
          padding: const EdgeInsetsDirectional.fromSTEB(18, 50, 18, 0),
          child: Column(
            children: [
              CommonText(name, fontSize: 18, weight: FontWeight.w500),
              const Gap(18),
              child,
            ],
          ),
        ),
        _ProfileAvatar(
          showCameraButton: showCameraButton,
          onPickPhoto: onPickPhoto,
          photoUrl: photoUrl,
          isUploadingPhoto: isUploadingPhoto,
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.showCameraButton,
    this.onPickPhoto,
    this.photoUrl,
    this.isUploadingPhoto = false,
  });

  final bool showCameraButton;
  final VoidCallback? onPickPhoto;
  final String? photoUrl;
  final bool isUploadingPhoto;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;

    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: 80,
            height: 80,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryAlpha10),
              boxShadow: const [
                BoxShadow(color: AppColors.white, spreadRadius: 10),
              ],
            ),
            child: hasPhoto
                ? Builder(
                    builder: (context) {
                      // Without memCacheWidth/Height, a full-resolution
                      // uploaded logo (accepted up to 8 MB) is decoded at
                      // native size just to render this 80x80 circle.
                      final cacheDimension =
                          (80 * MediaQuery.of(context).devicePixelRatio)
                              .round();
                      return CachedNetworkImage(
                        imageUrl: photoUrl!,
                        fit: BoxFit.cover,
                        memCacheWidth: cacheDimension,
                        memCacheHeight: cacheDimension,
                        errorWidget: (_, _, _) => SvgPicture.asset(
                          AppSvgIcons.profileAvatarIcon,
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                  )
                : SvgPicture.asset(
                    AppSvgIcons.profileAvatarIcon,
                    fit: BoxFit.cover,
                  ),
          ),
          if (isUploadingPhoto)
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black38,
              ),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                ),
              ),
            ),
          if (showCameraButton)
            Positioned(
              bottom: -6,
              child: Semantics(
                button: true,
                label: context.translate.profileChangePhoto,
                child: GestureDetector(
                  onTap: isUploadingPhoto ? null : onPickPhoto,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    // A bare 24x24 icon is well under the ~48dp minimum
                    // recommended touch target — this keeps the icon's
                    // visual size but expands the actual tappable area.
                    width: 44,
                    height: 44,
                    child: Center(
                      child: SvgPicture.asset(
                        AppSvgIcons.profilePickPhotoIcon,
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
