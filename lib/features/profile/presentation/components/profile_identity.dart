import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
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
  });

  final String name;
  final Widget child;
  final bool showCameraButton;
  final VoidCallback? onPickPhoto;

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
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.showCameraButton, this.onPickPhoto});

  final bool showCameraButton;
  final VoidCallback? onPickPhoto;

  @override
  Widget build(BuildContext context) {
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
            child: SvgPicture.asset(
              AppSvgIcons.profileAvatarIcon,
              fit: BoxFit.cover,
            ),
          ),
          if (showCameraButton)
            Positioned(
              bottom: 0,
              child: GestureDetector(
                onTap: onPickPhoto,
                child: SvgPicture.asset(
                  AppSvgIcons.profilePickPhotoIcon,
                  width: 24,
                  height: 24,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
