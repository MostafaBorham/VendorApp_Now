import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_tabs.dart';

Widget _buildTestable({
  required int selectedIndex,
  required ValueChanged<int> onSelected,
  required ValueNotifier<int> inPreparationCount,
  ValueNotifier<int>? newCount,
  bool isStoreActive = true,
}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: ProviderScope(
      child: Scaffold(
        body: OrdersTabs(
          selectedIndex: selectedIndex,
          onSelected: onSelected,
          isStoreActive: isStoreActive,
          inPreparationCountListenable: inPreparationCount,
          newCountListenable: newCount ?? ValueNotifier<int>(0),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'a horizontal drag over the tab content never changes the selected tab '
    '— only an explicit tap on the tab bar does, so it can never drift out '
    'of sync with the parent-owned selectedIndex (regression: an unintended '
    'swipe/mouse-wheel scroll used to silently page the content to the last '
    'tab without the parent ever finding out)',
    (tester) async {
      final selections = <int>[];
      final inPreparationCount = ValueNotifier<int>(0);
      addTearDown(inPreparationCount.dispose);

      await tester.pumpWidget(
        _buildTestable(
          selectedIndex: 0,
          onSelected: selections.add,
          inPreparationCount: inPreparationCount,
        ),
      );
      // A bounded pump, not pumpAndSettle: the tabs beneath make their own
      // real (unmocked) network calls in this test and never truly go idle.
      await tester.pump(const Duration(milliseconds: 50));

      // Repeatedly drag the content area leftward, the way a continued
      // mouse-wheel/trackpad scroll or an accidental swipe would.
      for (var i = 0; i < 5; i++) {
        await tester.drag(find.byType(TabBarView), const Offset(-400, 0));
        await tester.pump(const Duration(milliseconds: 50));
      }

      // Nothing was ever reported back to the parent...
      expect(selections, isEmpty);

      // ...and the New Orders tab (index 0) is still the one selected.
      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.controller!.index, 0);
    },
  );

  testWidgets(
    'the New tab badge shows the new-orders count, not the in-preparation one '
    '(regression: both tabs were wired to inPreparationCountListenable, so the '
    'New tab silently displayed the in-preparation count)',
    (tester) async {
      final inPreparationCount = ValueNotifier<int>(0);
      final newCount = ValueNotifier<int>(3);
      addTearDown(inPreparationCount.dispose);
      addTearDown(newCount.dispose);

      await tester.pumpWidget(
        _buildTestable(
          selectedIndex: 0,
          onSelected: (_) {},
          inPreparationCount: inPreparationCount,
          newCount: newCount,
          // The badges live in the TabBar, so the tab *content* is irrelevant
          // here — closing the store swaps it for a static view and keeps the
          // real tabs' network calls out of this test.
          isStoreActive: false,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      // In-preparation is 0 so it renders no badge — a '3' can only come from
      // the New tab reading its own notifier.
      expect(find.text('3'), findsOneWidget);
    },
  );
}
