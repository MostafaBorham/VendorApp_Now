import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:svg_flutter/svg_flutter.dart';

import '../theme/app_colors.dart';

class AuthTopBanner extends StatelessWidget {
  const AuthTopBanner({super.key, required this.onBackPressed});

  final VoidCallback onBackPressed;

  @override
  Widget build(BuildContext context) {
    final backTooltip = MaterialLocalizations.of(context).backButtonTooltip;

    return Container(
      height: MediaQuery.sizeOf(context).width * 0.3,
      decoration: const BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: SvgPicture.asset(AppSvgIcons.clippedLogoIcon, width: 150),
            ),
          ),
          PositionedDirectional(
            bottom: 12,
            start: 20,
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
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(
                          BorderSide(color: AppColors.buttonEnabled, width: 1),
                        ),
                      ),
                      child: SvgPicture.asset(AppSvgIcons.brokenArrowIcon),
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
