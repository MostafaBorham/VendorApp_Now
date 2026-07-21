import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/models/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_log_card.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_log.dart';
import 'package:skeletonizer/skeletonizer.dart';

VendorOrder _order(String uuid, {required String status}) {
  return VendorOrder.fromJson({
    'uuid': uuid,
    'order_number': uuid,
    'status': status,
    'delivery_address': 'Riyadh',
    'subtotal': 100,
    'delivery_fee': 15,
    'tax_amount': 15,
    'total_amount': 130,
    'items': [
      {'product_name': 'Widget', 'quantity': 1, 'unit_price': 100, 'total_price': 100},
    ],
  });
}

class FakeVendorOrdersRepository extends VendorOrdersRepository {
  List<VendorOrder> ordersToReturn = [];
  bool shouldThrowOnFetch = false;
  int fetchCallCount = 0;

  /// When set, [fetchOrdersLog] blocks until this completes, so a test can
  /// inspect the mid-load (skeleton) state.
  Completer<void>? fetchGate;

  @override
  Future<List<VendorOrder>> fetchOrdersLog() async {
    fetchCallCount++;
    if (fetchGate != null) {
      await fetchGate!.future;
    }
    if (shouldThrowOnFetch) {
      throw const VendorOrdersException();
    }
    return ordersToReturn;
  }

  @override
  void dispose() {}
}

Finder _orderNumberShowing(String substring) {
  return find.byWidgetPredicate(
    (widget) => widget is RichText && widget.text.toPlainText().contains(substring),
  );
}

Widget _buildTestable(FakeVendorOrdersRepository repository) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: OrdersLogTab(repository: repository)),
  );
}

void main() {
  testWidgets(
    'shows a skeletonized placeholder list while the initial load is in '
    'flight, replaced by the real data once it resolves',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1', status: 'delivered')]
        ..fetchGate = Completer<void>();

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pump();

      expect(
        tester.widget<SkeletonizerScope>(find.byType(SkeletonizerScope)).enabled,
        isTrue,
      );
      expect(find.byType(OrderLogCard), findsWidgets);

      repository.fetchGate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(SkeletonizerScope), findsNothing);
      expect(_orderNumberShowing('#order-1'), findsOneWidget);
    },
  );

  testWidgets('fetches and shows history orders on initial load', (tester) async {
    final repository = FakeVendorOrdersRepository()
      ..ordersToReturn = [_order('order-1', status: 'delivered')];

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(_orderNumberShowing('#order-1'), findsOneWidget);
    expect(repository.fetchCallCount, 1);
  });

  testWidgets('shows the empty state when there is no order history', (tester) async {
    final repository = FakeVendorOrdersRepository();

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(find.text('No orders logged yet.'), findsOneWidget);
  });

  testWidgets(
    'shows an error state with retry when the fetch fails, and retry re-fetches',
    (tester) async {
      final repository = FakeVendorOrdersRepository()..shouldThrowOnFetch = true;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't Load Orders"), findsOneWidget);

      repository.shouldThrowOnFetch = false;
      repository.ordersToReturn = [_order('order-1', status: 'delivered')];
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(_orderNumberShowing('#order-1'), findsOneWidget);
      expect(repository.fetchCallCount, 2);
    },
  );

  group('status badge', () {
    testWidgets('a delivered order is badged Completed', (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1', status: 'delivered')];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(find.text('Completed'), findsOneWidget);
    });

    testWidgets('a rejected order is badged Rejected, not Completed', (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1', status: 'rejected')];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(find.text('Rejected'), findsOneWidget);
      expect(find.text('Completed'), findsNothing);
    });

    testWidgets(
      'a customer-cancelled order appears in the log, badged Cancelled and not Completed',
      (tester) async {
        final repository = FakeVendorOrdersRepository()
          ..ordersToReturn = [_order('order-1', status: 'cancelled')];

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();

        expect(_orderNumberShowing('#order-1'), findsOneWidget);
        expect(find.text('Cancelled'), findsOneWidget);
        expect(find.text('Completed'), findsNothing);
      },
    );
  });
}
