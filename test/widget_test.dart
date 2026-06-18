import 'package:flutter_test/flutter_test.dart';

import 'package:nowdelivery_vendor_app/main.dart';

void main() {
  testWidgets('Login screen renders expected content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NowDeliveryVendorApp());

    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });
}
