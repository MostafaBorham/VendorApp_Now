import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_header_background.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// App bar for every screen except the home/orders screen: centred title, the
/// watermark on the start edge, and a back button sitting on top of it whenever
/// there is a route to pop.
class CommonAppBarWithBackButton extends StatelessWidget
    implements PreferredSizeWidget {
  const CommonAppBarWithBackButton({super.key, this.title, this.trailing});

  final String? title;

  /// Optional widget on the end edge, opposite the back button — the ticket
  /// chat puts its status badge there. Without one the slot stays an empty
  /// mirror of the back button so the title keeps its optical centre.
  final Widget? trailing;

  static const double _toolbarHeight = 68;

  @override
  Widget build(BuildContext context) {
    final bool canPop = ModalRoute.of(context)?.canPop ?? false;

    return AppBar(
      toolbarHeight: _toolbarHeight,
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 0,
      flexibleSpace: const AppHeaderBackground(logoAtStart: true),
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            SizedBox(
              width: AppHeaderBackButton.size,
              height: AppHeaderBackButton.size,
              child: canPop ? const AppHeaderBackButton() : null,
            ),
            const Gap(12),
            Expanded(
              child: CommonText(
                title ?? context.translate.commonOrderDetails,
                fontSize: 18,
                weight: FontWeight.w500,
                color: AppColors.neutral100,
                alignment: TextAlign.center,
                maxlines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Gap(12),
            // Mirrors the back button's slot so the title stays optically
            // centred, matching the design's hidden trailing button.
            trailing ?? const SizedBox(width: AppHeaderBackButton.size),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(_toolbarHeight);
}
