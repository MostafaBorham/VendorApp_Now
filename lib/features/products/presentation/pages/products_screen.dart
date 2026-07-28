import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/nav_bar.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import 'package:nowdelivery_vendor_app/features/products/presentation/widgets/products_body.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.productsManagementTitle,
      ),
      backgroundColor: AppColors.neutral100,
      bottomNavigationBar: HomeBottomNavigationBar(),
      body: const Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: 18),
        child: ProductsBody(),
      ),
    );
  }
}
