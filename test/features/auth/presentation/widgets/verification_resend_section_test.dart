import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/widgets/verification_resend_section.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );
}

void main() {
  group('VerificationResendSection', () {
    testWidgets('renders a MM:SS countdown and disables resend while active', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          VerificationResendSection(
            remainingSeconds: 65,
            onResendPressed: () {},
          ),
        ),
      );

      final section = find.byType(VerificationResendSection);

      // 65s -> "01:05"
      final text = tester
          .widgetList<RichText>(
            find.descendant(of: section, matching: find.byType(RichText)),
          )
          .map((r) => r.text.toPlainText())
          .join();
      expect(text, contains('01:05'));

      final gesture = tester.widget<GestureDetector>(
        find.descendant(of: section, matching: find.byType(GestureDetector)),
      );
      expect(
        gesture.onTap,
        isNull,
        reason: 'resend must be disabled while counting down',
      );
    });

    testWidgets('enables resend once the countdown reaches zero', (
      tester,
    ) async {
      var taps = 0;

      await tester.pumpWidget(
        _wrap(
          VerificationResendSection(
            remainingSeconds: 0,
            onResendPressed: () => taps++,
          ),
        ),
      );

      final section = find.byType(VerificationResendSection);

      final text = tester
          .widgetList<RichText>(
            find.descendant(of: section, matching: find.byType(RichText)),
          )
          .map((r) => r.text.toPlainText())
          .join();
      expect(text, contains('00:00'));

      final gesture = tester.widget<GestureDetector>(
        find.descendant(of: section, matching: find.byType(GestureDetector)),
      );
      expect(gesture.onTap, isNotNull);

      gesture.onTap!();
      expect(taps, 1);
    });
  });
}
