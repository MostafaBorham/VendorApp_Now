import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/new_orders_tab.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_countdown.dart';

class _FakeRepo extends VendorOrdersRepositoryImpl {
  final List<VendorOrder> orders;
  _FakeRepo(this.orders);

  @override
  Future<List<VendorOrder>> fetchPendingOrders() async => orders;

  @override
  void dispose() {}
}

VendorOrder _overdueOrder(String uuid, {required DateTime respondByAt}) {
  return VendorOrderMapper.fromMap({
    'uuid': uuid,
    'order_number': uuid,
    'status': 'pending',
    'delivery_address': 'Riyadh',
    'subtotal': 100,
    'delivery_fee': 15,
    'tax_amount': 15,
    'total_amount': 130,
    'respond_by_at': respondByAt.toIso8601String(),
    'items': [
      {
        'product_name': 'Widget',
        'quantity': 1,
        'unit_price': 100,
        'total_price': 100,
      },
    ],
  });
}

String? _lastText(WidgetTester tester) {
  return tester
      .widgetList<Text>(
        find.descendant(
          of: find.byType(OrderCountdown),
          matching: find.byType(Text),
        ),
      )
      .lastOrNull
      ?.data;
}

void main() {
  // Fixed for the whole test: OrderCountdown's own tick-by-tick arithmetic
  // is driven purely by tester.pump's fake timer, not by the clock — the
  // clock only matters for OrderCountdown.initState's one-time
  // deadline-vs-now snapshot, which must be deterministic here regardless
  // of how much real wall-clock time this test actually takes to run.
  final fixedNow = DateTime(2026, 1, 1, 12);

  testWidgets(
    'overtime keeps counting from where it was after switching away to '
    "another screen (IndexedStack-style, as the app's own bottom nav does) "
    "and back — it isn't rebuilt from scratch just because it's temporarily "
    'not the visible one',
    (tester) async {
      await withClock(Clock.fixed(fixedNow), () async {
        // Already 3 seconds overdue when fetched.
        final repo = _FakeRepo([
          _overdueOrder(
            'o1',
            respondByAt: fixedNow.subtract(const Duration(seconds: 3)),
          ),
        ]);

        final index = ValueNotifier<int>(0);

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: ValueListenableBuilder<int>(
                valueListenable: index,
                builder: (context, value, _) => IndexedStack(
                  index: value,
                  children: [
                    NewOrdersTab(repository: repo),
                    const Center(child: Text('Some other page')),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        expect(_lastText(tester), '03'); // 3s overtime already

        await tester.pump(const Duration(seconds: 2));
        expect(_lastText(tester), '05'); // ticked up to 5s

        // Navigate away: swap the visible child in the IndexedStack.
        index.value = 1;
        await tester.pump();
        expect(find.text('Some other page'), findsOneWidget);

        // 4 more seconds pass while "on the other page".
        await tester.pump(const Duration(seconds: 4));

        // Navigate back.
        index.value = 0;
        await tester.pump();

        // 9s total overtime (3 initial + 2 + 4), not reset to 00.
        expect(_lastText(tester), '09');
      });
    },
  );

  testWidgets(
    'overtime keeps counting from where it was after pushing a new route '
    'on top (e.g. viewing order details) and popping back — the tab '
    "underneath is never actually disposed, just temporarily obscured",
    (tester) async {
      await withClock(Clock.fixed(fixedNow), () async {
        final repo = _FakeRepo([
          _overdueOrder(
            'o1',
            respondByAt: fixedNow.subtract(const Duration(seconds: 3)),
          ),
        ]);

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(body: NewOrdersTab(repository: repo)),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        expect(_lastText(tester), '03');
        await tester.pump(const Duration(seconds: 2));
        expect(_lastText(tester), '05');

        // Push a full-screen route on top, the way tapping into order
        // details does via Navigator.of(context).push(MaterialPageRoute(...)).
        final navigator = tester.state<NavigatorState>(find.byType(Navigator));
        navigator.push(
          MaterialPageRoute(
            builder: (_) => const Scaffold(body: Text('Details')),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Details'), findsOneWidget);

        // 4 more seconds pass while the details page is on top.
        await tester.pump(const Duration(seconds: 4));

        navigator.pop();
        await tester.pumpAndSettle();

        // ~9s total overtime (give or take the route transition's own
        // frame-by-frame settle time), not reset to 00 — the point of
        // this test.
        final shown = int.parse(_lastText(tester)!);
        expect(shown, greaterThanOrEqualTo(9));
        expect(shown, lessThan(20));
      });
    },
  );

  testWidgets('overtime keeps counting from where it was after switching to a '
      'sibling tab (In Preparation / Orders Log) and back to New Orders — '
      'the same keep-alive TabBarView setup OrdersTabs uses', (tester) async {
    await withClock(Clock.fixed(fixedNow), () async {
      final repo = _FakeRepo([
        _overdueOrder(
          'o1',
          respondByAt: fixedNow.subtract(const Duration(seconds: 3)),
        ),
      ]);

      final controller = TabController(length: 2, vsync: const TestVSync());

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: TabBarView(
              controller: controller,
              children: [
                NewOrdersTab(repository: repo),
                const Center(child: Text('Orders Log tab')),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(_lastText(tester), '03');
      await tester.pump(const Duration(seconds: 2));
      expect(_lastText(tester), '05');

      // Switch to the sibling tab, the way tapping "Orders Log" does.
      controller.index = 1;
      await tester.pumpAndSettle();
      expect(find.text('Orders Log tab'), findsOneWidget);

      await tester.pump(const Duration(seconds: 4));

      // Switch back to New Orders.
      controller.index = 0;
      await tester.pumpAndSettle();

      // ~9s total overtime (give or take the tab-switch animation's own
      // frame-by-frame settle time), not reset to 00 — the point of
      // this test.
      final shown = int.parse(_lastText(tester)!);
      expect(shown, greaterThanOrEqualTo(9));
      expect(shown, lessThan(20));
    });
  });
}
