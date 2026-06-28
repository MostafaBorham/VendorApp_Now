import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CommonAppBar({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 100,
      title: CommonText(
        title,
        fontSize: 18,
        weight: FontWeight.w500,
        color: AppColors.neutral100,
      ),
      centerTitle: true,
      flexibleSpace: SvgPicture.asset(
        "assets/icons/header.svg",
        fit: BoxFit.fill,
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(98);
}
