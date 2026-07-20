import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/models/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/in_preparation_tab.dart';

VendorOrder _order(String uuid, {String status = 'accepted'}) {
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
  bool shouldThrowOnMarkReady = false;

  int fetchCallCount = 0;
  int markReadyCallCount = 0;
  String? lastReadyUuid;

  /// When set, [markReady] blocks until this completes, so a test can hold a
  /// request "in flight" and control exactly when it resolves.
  Completer<void>? markReadyGate;

  @override
  Future<List<VendorOrder>> fetchInProgressOrders() async {
    fetchCallCount++;
    return ordersToReturn;
  }

  @override
  Future<void> markReady(String uuid) async {
    markReadyCallCount++;
    if (markReadyGate != null) {
      await markReadyGate!.future;
    }
    if (shouldThrowOnMarkReady) {
      throw const VendorOrdersException();
    }
    lastReadyUuid = uuid;
  }

  @override
  void dispose() {}
}

Widget _buildTestable(FakeVendorOrdersRepository repository) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: InPreparationTab(repository: repository)),
  );
}

void main() {
  testWidgets(
    'marking an order ready flips its card locally without refetching the list',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(repository.fetchCallCount, 1);
      expect(find.text('Ready For Delivery'), findsOneWidget);

      await tester.tap(find.text('Ready For Delivery'));
      await tester.pumpAndSettle();

      expect(repository.lastReadyUuid, 'order-1');
      // Still a single fetch — the ready flip must be a local update, not a
      // full network refetch of the whole list.
      expect(repository.fetchCallCount, 1);
      expect(find.text('Waiting for the courier to arrive...'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping Ready For Delivery again while the first request is still in '
    'flight is ignored',
    (tester) async {
      final gate = Completer<void>();
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')]
        ..markReadyGate = gate;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      // Locate the button by type rather than its text label: once the
      // request is in flight the label is replaced by a spinner, so a
      // text-based finder would no longer find anything to tap.
      final readyButton = find.byType(PrimaryActionButton);

      await tester.tap(readyButton);
      await tester.pump();

      // Rapid extra taps while the first request hasn't resolved yet.
      await tester.tap(readyButton);
      await tester.tap(readyButton);
      await tester.pump();

      expect(repository.markReadyCallCount, 1);

      gate.complete();
      await tester.pumpAndSettle();

      expect(repository.markReadyCallCount, 1);
      expect(find.text('Waiting for the courier to arrive...'), findsOneWidget);
    },
  );

  testWidgets(
    'a failed mark-ready leaves the card in its original state',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')]
        ..shouldThrowOnMarkReady = true;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ready For Delivery'));
      await tester.pumpAndSettle();

      expect(find.text('Ready For Delivery'), findsOneWidget);
      expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
    },
  );
}
