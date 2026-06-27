import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

import 'auth_top_banner.dart';

class AppAuthScaffold extends StatelessWidget {
  const AppAuthScaffold({super.key, required this.body});
  final Widget body;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          AuthTopBanner(onBackPressed: () => Navigator.of(context).maybePop()),
          Expanded(child: body),
        ],
      ),
    );
  }
}
