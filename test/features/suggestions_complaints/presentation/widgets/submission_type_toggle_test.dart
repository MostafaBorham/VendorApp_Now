import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/constants/complaint_submission_type.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/widgets/submission_type_toggle.dart';

Widget _buildTestable({
  required ComplaintSubmissionType type,
  required ValueChanged<ComplaintSubmissionType> onChanged,
}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: SubmissionTypeToggle(type: type, onChanged: onChanged),
    ),
  );
}

void main() {
  testWidgets('shows both labels regardless of which is currently selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestable(
        type: ComplaintSubmissionType.suggestion,
        onChanged: (_) {},
      ),
    );

    expect(find.text('Suggestion'), findsOneWidget);
    expect(find.text('Complaint'), findsOneWidget);
  });

  testWidgets(
    'exposes a single toggled, labelled, tappable semantics node reflecting '
    'the current selection',
    (tester) async {
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        _buildTestable(
          type: ComplaintSubmissionType.complaint,
          onChanged: (_) {},
        ),
      );

      expect(
        tester.getSemantics(find.byType(SubmissionTypeToggle)),
        matchesSemantics(
          label: 'Complaint',
          isButton: true,
          hasToggledState: true,
          isToggled: true,
          hasTapAction: true,
        ),
      );

      semantics.dispose();
    },
  );

  testWidgets('reflects "Suggestion" in its semantics when not a complaint', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      _buildTestable(
        type: ComplaintSubmissionType.suggestion,
        onChanged: (_) {},
      ),
    );

    expect(
      tester.getSemantics(find.byType(SubmissionTypeToggle)),
      matchesSemantics(
        label: 'Suggestion',
        isButton: true,
        hasToggledState: true,
        isToggled: false,
        hasTapAction: true,
      ),
    );

    semantics.dispose();
  });

  testWidgets(
    'tapping the visible pill switch while on suggestion selects complaint',
    (tester) async {
      ComplaintSubmissionType? selected;

      await tester.pumpWidget(
        _buildTestable(
          type: ComplaintSubmissionType.suggestion,
          onChanged: (value) => selected = value,
        ),
      );

      expect(find.byTooltip('Switch submission type'), findsOneWidget);

      await tester.tap(find.byType(InkResponse));
      await tester.pump();

      expect(selected, ComplaintSubmissionType.complaint);
    },
  );

  testWidgets(
    'tapping the visible pill switch while on complaint selects suggestion',
    (tester) async {
      ComplaintSubmissionType? selected;

      await tester.pumpWidget(
        _buildTestable(
          type: ComplaintSubmissionType.complaint,
          onChanged: (value) => selected = value,
        ),
      );

      expect(find.byTooltip('Switch submission type'), findsOneWidget);

      await tester.tap(find.byType(InkResponse));
      await tester.pump();

      expect(selected, ComplaintSubmissionType.suggestion);
    },
  );
}
