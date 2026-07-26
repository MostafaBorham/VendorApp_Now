import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/widgets/availability_toggle.dart';

Widget _buildTestable({required bool isAvailable, required ValueChanged<bool> onChanged}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: AvailabilityToggle(isAvailable: isAvailable, onChanged: onChanged),
    ),
  );
}

void main() {
  testWidgets(
    'exposes a single toggled, labelled, tappable semantics node reflecting '
    'the current availability',
    (tester) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        _buildTestable(isAvailable: true, onChanged: (_) {}),
      );

      expect(
        tester.getSemantics(find.byType(AvailabilityToggle)),
        matchesSemantics(
          label: 'Available',
          isButton: true,
          hasToggledState: true,
          isToggled: true,
          hasTapAction: true,
        ),
      );

      semantics.dispose();
    },
  );

  testWidgets(
    'reflects "Not Available" in its semantics when off',
    (tester) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        _buildTestable(isAvailable: false, onChanged: (_) {}),
      );

      expect(
        tester.getSemantics(find.byType(AvailabilityToggle)),
        matchesSemantics(
          label: 'Not Available',
          isButton: true,
          hasToggledState: true,
          isToggled: false,
          hasTapAction: true,
        ),
      );

      semantics.dispose();
    },
  );

  testWidgets(
    'invoking the semantics tap action toggles the value, same as a manual tap',
    (tester) async {
      final semantics = tester.ensureSemantics();
      bool? result;

      await tester.pumpWidget(
        _buildTestable(
          isAvailable: false,
          onChanged: (value) => result = value,
        ),
      );

      // rootPipelineOwner (the suggested replacement) doesn't carry the
      // semantics tree ensureSemantics() attaches here; this is still the
      // functional way to dispatch a semantics action directly in a
      // widget test.
      // ignore: deprecated_member_use
      tester.binding.pipelineOwner.semanticsOwner!.performAction(
        tester.getSemantics(find.byType(AvailabilityToggle)).id,
        SemanticsAction.tap,
      );
      await tester.pump();

      expect(result, isTrue);

      semantics.dispose();
    },
  );

  testWidgets('tapping the visible pill switch still calls onChanged', (
    tester,
  ) async {
    bool? result;

    await tester.pumpWidget(
      _buildTestable(isAvailable: true, onChanged: (value) => result = value),
    );

    // The whole row (not just the pill) is tappable — accessibility fix so
    // the touch target isn't limited to the 44x24 pill alone.
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pump();

    expect(result, isFalse);
  });
}
