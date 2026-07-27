import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

import 'auth_top_banner.dart';

typedef AuthScaffoldSectionBuilder =
    Widget Function(BuildContext context, BoxConstraints constraints);

class AppAuthScaffold extends StatelessWidget {
  const AppAuthScaffold({
    super.key,
    this.body,
    this.bodyBuilder,
    this.headerBuilder,
    this.backgroundColor = AppColors.white,
    this.backgroundGradient,
    this.useSafeArea = false,
    this.safeAreaBottom = false,
  }) : assert(
         body != null || bodyBuilder != null,
         'Either body or bodyBuilder must be provided.',
       );

  final Widget? body;
  final AuthScaffoldSectionBuilder? bodyBuilder;
  final AuthScaffoldSectionBuilder? headerBuilder;
  final Color backgroundColor;

  /// Painted behind [body]/[headerBuilder] instead of [backgroundColor] when
  /// set — the login screen's green-to-lime wash, for instance.
  final Gradient? backgroundGradient;
  final bool useSafeArea;
  final bool safeAreaBottom;

  @override
  Widget build(BuildContext context) {
    Widget content = LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: [
            headerBuilder?.call(context, constraints) ??
                AuthTopBanner(
                  onBackPressed: () => Navigator.of(context).maybePop(),
                ),
            Expanded(child: bodyBuilder?.call(context, constraints) ?? body!),
          ],
        );
      },
    );

    if (useSafeArea) {
      content = SafeArea(bottom: safeAreaBottom, child: content);
    }

    if (backgroundGradient != null) {
      content = DecoratedBox(
        decoration: BoxDecoration(gradient: backgroundGradient),
        child: content,
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary500Main,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: backgroundColor,
        resizeToAvoidBottomInset: true,
        body: content,
      ),
    );
  }
}
