import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// App bar for the order-details screen: a centred title over the branded green
/// header, with a white circular back button. The background and chevron are
/// placeholder assets, not redesigned.
class CommonAppBarWithBackButton extends StatelessWidget
    implements PreferredSizeWidget {
  const CommonAppBarWithBackButton({super.key, this.title});

  /// When null, falls back to the localized "Order Details" title.
  final String? title;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 100,
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      title: CommonText(
        title ?? context.translate.commonOrderDetails,
        fontSize: 18,
        weight: FontWeight.w500,
        color: AppColors.neutral100,
      ),
      leadingWidth: 64,
      leading: const Padding(
        padding: EdgeInsetsDirectional.only(start: 18),
        child: _BackButton(),
      ),
      flexibleSpace: SvgPicture.asset(AppSvgIcons.headerIcon, fit: BoxFit.fill),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(98);
}

/// White circle holding the green back chevron.
class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).maybePop(),
      child: Padding(
        padding: EdgeInsetsDirectional.only(top: 5),
        child: SvgPicture.asset(AppSvgIcons.arrowBack),
      ),
    );
  }
}
