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
    'delivery_address': 'A long delivery address to keep each card tall, $uuid',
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

String? _secondsTextFor(WidgetTester tester, String uuid) {
  final countdown = find.descendant(
    of: find.byKey(ValueKey(uuid)),
    matching: find.byType(OrderCountdown),
  );
  if (countdown.evaluate().isEmpty) return null;
  return tester
      .widgetList<Text>(
        find.descendant(of: countdown, matching: find.byType(Text)),
      )
      .lastOrNull
      ?.data;
}

void main() {
  testWidgets(
    'overtime keeps counting from where it was after the card scrolls out '
    "of the list's cache extent and back into view — a lazily-built "
    'ListView disposes offscreen items just like navigating away does, so '
    'this needed the same fix',
    (tester) async {
      // Advanced by hand in lockstep with each tester.pump(duration) below —
      // tester.pump fakes the Timer/frame clock but not the real wall clock,
      // so this stands in for however much real time actually passes at
      // each step, exactly as it would outside a test.
      var now = DateTime(2026, 1, 1, 12);

      // Already 3 seconds overdue when fetched. Plenty of orders after it
      // so scrolling down has somewhere to go, comfortably past any sliver
      // cache extent.
      final repo = _FakeRepo([
        _overdueOrder(
          'o1',
          respondByAt: now.subtract(const Duration(seconds: 3)),
        ),
        for (var i = 2; i <= 20; i++)
          _overdueOrder(
            'o$i',
            respondByAt: now.add(const Duration(minutes: 10)),
          ),
      ]);

      await withClock(Clock.fixed(now), () async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: SizedBox(
                height: 500,
                child: NewOrdersTab(repository: repo),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
      });

      expect(_secondsTextFor(tester, 'o1'), '03');
      await tester.pump(const Duration(seconds: 2));
      expect(_secondsTextFor(tester, 'o1'), '05');
      now = now.add(const Duration(seconds: 2));

      // Scroll far enough down that the first card leaves the viewport
      // (and its cache extent) entirely.
      await tester.drag(find.byType(NewOrdersTab), const Offset(0, -6000));
      await tester.pump();
      expect(find.byKey(const ValueKey('o1')), findsNothing);

      // 4 real seconds pass while it's scrolled away.
      await tester.pump(const Duration(seconds: 4));
      now = now.add(const Duration(seconds: 4));

      // Scroll back to the top — this rebuilds the card fresh, so whatever
      // OrderCountdown.initState reads as "now" here must be the real
      // current time for the fix to matter.
      await withClock(Clock.fixed(now), () async {
        await tester.drag(find.byType(NewOrdersTab), const Offset(0, 6000));
        await tester.pump();
      });

      // 9s total overtime (3 initial + 2 + 4), not reset to 00.
      expect(_secondsTextFor(tester, 'o1'), '09');
    },
  );
}
