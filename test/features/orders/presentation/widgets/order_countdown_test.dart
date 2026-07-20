import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_countdown.dart';

Widget _buildTestable(Duration duration) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: OrderCountdown(duration: duration)),
  );
}

Color? _secondsBoxColor(WidgetTester tester) {
  // The seconds box is the second _TimeBox — its Container is the last one
  // in paint order among the countdown's two digit boxes.
  final containers = tester
      .widgetList<Container>(find.descendant(
        of: find.byType(OrderCountdown),
        matching: find.byType(Container),
      ))
      .toList();
  final decoration = containers.last.decoration as BoxDecoration;
  return decoration.color;
}

String? _secondsBoxText(WidgetTester tester) {
  // Read the seconds box specifically (rather than find.text()) because
  // once both boxes read "00" (minutes under a minute, seconds at :00),
  // find.text('00') would ambiguously match both boxes.
  return tester
      .widgetList<Text>(find.descendant(
        of: find.byType(OrderCountdown),
        matching: find.byType(Text),
      ))
      .last
      .data;
}

void main() {
  testWidgets('counts down in green while time remains', (tester) async {
    await tester.pumpWidget(_buildTestable(const Duration(seconds: 10)));

    expect(find.text('10'), findsOneWidget);
    expect(_secondsBoxColor(tester), AppColors.surfaceGreenLight);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('09'), findsOneWidget);
    expect(_secondsBoxColor(tester), AppColors.surfaceGreenLight);
  });

  testWidgets(
    'turns red and counts up once well past the response deadline',
    (tester) async {
      await tester.pumpWidget(_buildTestable(const Duration(seconds: 2)));

      // Green while any time remains.
      expect(_secondsBoxColor(tester), AppColors.surfaceGreenLight);

      // Elapse well past the deadline in one go.
      await tester.pump(const Duration(seconds: 10));
      expect(_secondsBoxColor(tester), AppColors.errorLight);

      final overtimeAt10s = tester
          .widgetList<Text>(find.descendant(
            of: find.byType(OrderCountdown),
            matching: find.byType(Text),
          ))
          .last
          .data;

      // Still counting up further out — the overtime figure keeps growing
      // rather than freezing once expired.
      await tester.pump(const Duration(seconds: 10));
      expect(_secondsBoxColor(tester), AppColors.errorLight);
      final overtimeAt20s = tester
          .widgetList<Text>(find.descendant(
            of: find.byType(OrderCountdown),
            matching: find.byType(Text),
          ))
          .last
          .data;

      expect(overtimeAt20s, isNot(equals(overtimeAt10s)));
    },
  );

  testWidgets(
    'does not lose a tick at the exact deadline boundary — overtime tracks '
    'real elapsed seconds one-for-one',
    (tester) async {
      await tester.pumpWidget(_buildTestable(const Duration(seconds: 3)));

      expect(_secondsBoxText(tester), '03');
      expect(_secondsBoxColor(tester), AppColors.surfaceGreenLight);

      // Elapse 5 real seconds past the 3-second deadline in one go. With the
      // eaten-tick bug, the tick that flips to expired is dropped without
      // incrementing overtime, so the display would permanently lag 1 second
      // behind reality and read "04" here instead of "05".
      await tester.pump(const Duration(seconds: 8));
      expect(_secondsBoxText(tester), '05');
      expect(_secondsBoxColor(tester), AppColors.errorLight);
    },
  );

  testWidgets(
    'starts directly in the expired/overtime state when given an already-'
    'negative duration (order was overdue by fetch time)',
    (tester) async {
      await tester.pumpWidget(_buildTestable(const Duration(seconds: -5)));

      expect(find.text('05'), findsOneWidget);
      expect(_secondsBoxColor(tester), AppColors.errorLight);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('06'), findsOneWidget);
      expect(_secondsBoxColor(tester), AppColors.errorLight);
    },
  );
}
