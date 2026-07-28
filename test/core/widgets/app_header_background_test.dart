import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_header_background.dart';
import 'package:svg_flutter/svg.dart';

/// Each watermark asset is cropped for one physical edge, so the pairing of
/// (logical edge + text direction) → (asset, alignment) is the whole point of
/// the widget: get it wrong and the logo reads as cut off on the wrong side.
void main() {
  Future<void> pump(
    WidgetTester tester, {
    required bool logoAtStart,
    required TextDirection direction,
  }) {
    return tester.pumpWidget(
      Directionality(
        textDirection: direction,
        child: AppHeaderBackground(logoAtStart: logoAtStart),
      ),
    );
  }

  void expectLogo({required String asset, required Alignment alignment}) {
    final svg = find.byType(SvgPicture).evaluate().single.widget as SvgPicture;
    expect((svg.bytesLoader as SvgAssetLoader).assetName, asset);
    expect(
      (find.byType(Align).evaluate().last.widget as Align).alignment,
      alignment,
    );
  }

  testWidgets('start-edge logo hugs the right in Arabic', (tester) async {
    await pump(tester, logoAtStart: true, direction: TextDirection.rtl);
    expectLogo(
      asset: AppSvgIcons.clippedLogoIconArabic,
      alignment: Alignment.centerRight,
    );
  });

  testWidgets('start-edge logo hugs the left in English', (tester) async {
    await pump(tester, logoAtStart: true, direction: TextDirection.ltr);
    expectLogo(
      asset: AppSvgIcons.clippedLogoIcon,
      alignment: Alignment.centerLeft,
    );
  });

  testWidgets('end-edge logo hugs the left in Arabic', (tester) async {
    await pump(tester, logoAtStart: false, direction: TextDirection.rtl);
    expectLogo(
      asset: AppSvgIcons.clippedLogoIcon,
      alignment: Alignment.centerLeft,
    );
  });

  testWidgets('end-edge logo hugs the right in English', (tester) async {
    await pump(tester, logoAtStart: false, direction: TextDirection.ltr);
    expectLogo(
      asset: AppSvgIcons.clippedLogoIconArabic,
      alignment: Alignment.centerRight,
    );
  });
}
