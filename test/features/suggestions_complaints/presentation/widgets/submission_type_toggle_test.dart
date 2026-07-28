import 'dart:ui' show Tristate;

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
  testWidgets('offers both types as options', (tester) async {
    await tester.pumpWidget(
      _buildTestable(
        type: ComplaintSubmissionType.suggestion,
        onChanged: (_) {},
      ),
    );

    expect(find.text('Suggestion'), findsOneWidget);
    expect(find.text('Complaint'), findsOneWidget);
  });

  testWidgets('marks only the current type as the selected option', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      _buildTestable(
        type: ComplaintSubmissionType.complaint,
        onChanged: (_) {},
      ),
    );

    Tristate isSelected(String label) => tester
        .getSemantics(find.text(label))
        .getSemanticsData()
        .flagsCollection
        .isSelected;

    expect(isSelected('Complaint'), Tristate.isTrue);
    expect(isSelected('Suggestion'), Tristate.isFalse);

    semantics.dispose();
  });

  testWidgets('reports whichever option the vendor taps', (tester) async {
    final selections = <ComplaintSubmissionType>[];

    await tester.pumpWidget(
      _buildTestable(
        type: ComplaintSubmissionType.suggestion,
        onChanged: selections.add,
      ),
    );

    await tester.tap(find.text('Complaint'));
    await tester.tap(find.text('Suggestion'));
    await tester.pump();

    expect(selections, [
      ComplaintSubmissionType.complaint,
      ComplaintSubmissionType.suggestion,
    ]);
  });
}
