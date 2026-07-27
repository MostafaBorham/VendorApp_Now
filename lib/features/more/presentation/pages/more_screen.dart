import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/nav_bar.dart';
import 'package:nowdelivery_vendor_app/features/home/presentation/widgets/common_appbar.dart';

import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/more_body.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(title: context.translate.commonMore),
      backgroundColor: AppColors.white,
      bottomNavigationBar: const HomeBottomNavigationBar(),
      body: const MoreBody(),
    );
  }
}
