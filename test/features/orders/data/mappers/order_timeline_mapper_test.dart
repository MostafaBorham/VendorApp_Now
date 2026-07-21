import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/order_timeline_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/models/order_timeline_entry.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_activity_section.dart';

/// [OrderTimelineMapper.toSteps] needs a [BuildContext] for localized status
/// labels, so it's exercised through a minimal widget tree rather than called
/// as a plain unit.
Future<List<OrderTrackingStep>> _mapWithContext(
  WidgetTester tester,
  List<OrderTimelineEntry> entries,
) async {
  late List<OrderTrackingStep> result;

  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Builder(
        builder: (context) {
          result = OrderTimelineMapper.toSteps(context, entries);
          return const SizedBox.shrink();
        },
      ),
    ),
  );

  return result;
}

void main() {
  testWidgets('an empty timeline maps to no steps', (tester) async {
    final steps = await _mapWithContext(tester, const []);

    expect(steps, isEmpty);
  });

  testWidgets('an in-progress order marks every step but the last as completed', (
    tester,
  ) async {
    final steps = await _mapWithContext(tester, [
      OrderTimelineEntry(status: 'pending', occurredAt: DateTime(2026, 1, 1, 10, 0)),
      OrderTimelineEntry(status: 'accepted', occurredAt: DateTime(2026, 1, 1, 10, 5)),
      OrderTimelineEntry(status: 'preparing', occurredAt: DateTime(2026, 1, 1, 10, 10)),
    ]);

    expect(steps, hasLength(3));
    expect(steps[0].status, StepStatus.completed);
    expect(steps[1].status, StepStatus.completed);
    expect(steps[2].status, StepStatus.current);
    expect(steps[0].title, 'Order placed');
    expect(steps[1].title, 'Accepted');
    expect(steps[2].title, 'Preparing');
  });

  testWidgets('a delivered order marks every step (including the last) as completed', (
    tester,
  ) async {
    final steps = await _mapWithContext(tester, [
      OrderTimelineEntry(status: 'pending', occurredAt: DateTime(2026, 1, 1)),
      OrderTimelineEntry(status: 'delivered', occurredAt: DateTime(2026, 1, 1)),
    ]);

    expect(steps.last.status, StepStatus.completed);
    expect(steps.last.title, 'Delivered');
  });

  testWidgets('a rejected order is completed (a dead end, not "in progress")', (
    tester,
  ) async {
    final steps = await _mapWithContext(tester, [
      OrderTimelineEntry(status: 'pending', occurredAt: DateTime(2026, 1, 1)),
      OrderTimelineEntry(status: 'rejected', occurredAt: DateTime(2026, 1, 1)),
    ]);

    expect(steps.last.status, StepStatus.completed);
    expect(steps.last.title, 'Rejected');
  });

  testWidgets('a cancelled order is completed (a dead end, not "in progress")', (
    tester,
  ) async {
    final steps = await _mapWithContext(tester, [
      OrderTimelineEntry(status: 'accepted', occurredAt: DateTime(2026, 1, 1)),
      OrderTimelineEntry(status: 'cancelled', occurredAt: DateTime(2026, 1, 1)),
    ]);

    expect(steps.last.status, StepStatus.completed);
    expect(steps.last.title, 'Cancelled');
  });
}
