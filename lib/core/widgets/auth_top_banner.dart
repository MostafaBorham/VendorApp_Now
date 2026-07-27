import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:svg_flutter/svg_flutter.dart';

import '../theme/app_colors.dart';

/// Green auth header: 68px of content below the status bar, a 44px circular
/// back button inset 18/12 from the leading top corner, and the watermark logo
/// hanging 70px past the leading edge so it clips like the design.
class AuthTopBanner extends StatelessWidget {
  const AuthTopBanner({super.key, required this.onBackPressed});

  final VoidCallback onBackPressed;

  @override
  Widget build(BuildContext context) {
    final backTooltip = MaterialLocalizations.of(context).backButtonTooltip;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.primary500Main,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 68,
          child: Stack(
            children: [
              const PositionedDirectional(
                start: -00,
                top: 9,
                child: SvgPicture(
                  SvgAssetLoader(AppSvgIcons.clippedLogoIcon),
                  width: 150,
                  height: 50,
                ),
              ),
              PositionedDirectional(
                top: 12,
                start: 18,
                child: Tooltip(
                  message: backTooltip,
                  child: Semantics(
                    button: true,
                    label: backTooltip,
                    child: Material(
                      color: Colors.transparent,
                      child: InkResponse(
                        onTap: onBackPressed,
                        radius: 24,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.neutral100,
                            shape: BoxShape.circle,
                            border: Border.fromBorderSide(
                              BorderSide(color: AppColors.primary600),
                            ),
                          ),
                          child: SvgPicture.asset(
                            AppSvgIcons.brokenArrowIcon,
                            width: 20,
                            height: 20,
                            matchTextDirection: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
