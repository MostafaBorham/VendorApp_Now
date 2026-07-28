import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/widgets/auth_top_banner.dart';
import 'package:svg_flutter/svg_flutter.dart';

void main() {
  testWidgets('AuthTopBanner matches the 390x68 design geometry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var pressed = 0;

    await tester.pumpWidget(
      MediaQuery(
        // Status bar the banner has to sit below while its green bleeds behind.
        data: const MediaQueryData(padding: EdgeInsets.only(top: 47)),
        child: MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: AuthTopBanner(onBackPressed: () => pressed++),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(AuthTopBanner)),
      const Size(390, 47 + 68),
    );

    // Back button: 44x44, inset 18 from the leading edge and 12 from the top.
    expect(
      tester.getRect(find.byType(InkResponse)),
      const Rect.fromLTWH(390 - 18 - 44, 47 + 12, 44, 44),
    );

    // Watermark logo sits flush against the leading edge, vertically centred.
    // The asset is already cropped to the 112px that stay on screen, so it must
    // not also hang off the edge — that would crop it a second time.
    expect(
      tester.getRect(find.byType(SvgPicture).first),
      const Rect.fromLTWH(390 - 112, 47 + 9, 112, 50),
    );

    await tester.tap(find.byType(InkResponse));
    expect(pressed, 1);
  });
}
