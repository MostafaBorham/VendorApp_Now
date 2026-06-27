import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/core/widgets/nav_bar.dart';
import 'package:svg_flutter/svg.dart';

import 'components/products_body.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(title: "Products Management"),
      backgroundColor: AppColors.neutral100,
      bottomNavigationBar: HomeBottomNavigationBar(),
      body: const Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: 18),
        child: ProductsBody(),
      ),
    );
  }
}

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
