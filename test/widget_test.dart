import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/main.dart';

void main() {
  testWidgets('App renders a root shell', (WidgetTester tester) async {
    await tester.pumpWidget(const NowDeliveryVendorApp());
    // Must outlast SplashScreen.bootstrapDelay, or its timer is still pending
    // when the tree is torn down.
    await tester.pump(const Duration(seconds: 5));

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is MaterialApp &&
            (widget.key == const ValueKey('app_loading') ||
                widget.key == const ValueKey('app_root') ||
                widget.key == const ValueKey('app_error')),
      ),
      findsOneWidget,
    );
  });
}
