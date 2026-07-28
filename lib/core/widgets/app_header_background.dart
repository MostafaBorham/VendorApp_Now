import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:svg_flutter/svg.dart';

/// The shared pieces every green header is built from: the plate behind it
/// ([AppHeaderBackground]) and the back button that sits on top of the
/// watermark ([AppHeaderBackButton]).

/// The green plate behind every app bar: fills the status bar too, rounds its
/// bottom corners, and hugs one edge with the clipped "NOW" watermark.
///
/// The two watermark assets are pre-cropped for the edge they sit against —
/// [AppSvgIcons.clippedLogoIcon] is cut on its left so it only reads correctly
/// against the left edge, and [AppSvgIcons.clippedLogoIconArabic] is cut on its
/// right. So the asset follows the *physical* edge, which [logoAtStart] plus the
/// ambient directionality resolves; neither one ever needs mirroring.
class AppHeaderBackground extends StatelessWidget {
  const AppHeaderBackground({super.key, required this.logoAtStart});

  /// Whether the watermark hugs the reading-direction start edge (right in
  /// Arabic, left in English) rather than the end edge.
  final bool logoAtStart;

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final bool atLeftEdge = logoAtStart != isRtl;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.primary500Main,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
      ),
      // The watermark is centred on the toolbar row, not on the whole plate,
      // so skip past the status bar before aligning.
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: Align(
          alignment: atLeftEdge ? Alignment.centerLeft : Alignment.centerRight,
          child: SvgPicture.asset(
            atLeftEdge
                ? AppSvgIcons.clippedLogoIcon
                : AppSvgIcons.clippedLogoIconArabic,
            height: 50,
          ),
        ),
      ),
    );
  }
}

/// The 44px circular back button headers put on top of the watermark.
///
/// The asset bakes in its own white pill and green ring and points at the
/// leading edge, so flutter_svg's `matchTextDirection` mirrors it for Arabic.
class AppHeaderBackButton extends StatelessWidget {
  const AppHeaderBackButton({super.key, this.onTap});

  static const double size = 44;

  /// Pops the current route when omitted.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final backTooltip = MaterialLocalizations.of(context).backButtonTooltip;

    return Tooltip(
      message: backTooltip,
      child: Semantics(
        button: true,
        label: backTooltip,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkResponse(
            onTap: onTap ?? () => Navigator.of(context).maybePop(),
            radius: size / 2,
            child: SvgPicture.asset(
              AppSvgIcons.arrowBack,
              width: size,
              height: size,
              matchTextDirection: true,
            ),
          ),
        ),
      ),
    );
  }
}
