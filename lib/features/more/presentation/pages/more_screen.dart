import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/nav_bar.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/more_body.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBarWithBackButton(title: context.translate.commonMore),
      backgroundColor: AppColors.white,
      bottomNavigationBar: const HomeBottomNavigationBar(),
      body: const MoreBody(),
    );
  }
}
