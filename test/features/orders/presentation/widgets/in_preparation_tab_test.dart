import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/in_preparation_order_card.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/in_preparation_tab.dart';
import 'package:skeletonizer/skeletonizer.dart';

VendorOrder _order(String uuid, {String status = 'preparing'}) {
  return VendorOrderMapper.fromMap({
    'uuid': uuid,
    'order_number': uuid,
    'status': status,
    'delivery_address': 'Riyadh',
    'subtotal': 100,
    'delivery_fee': 15,
    'tax_amount': 15,
    'total_amount': 130,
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

class FakeVendorOrdersRepository extends VendorOrdersRepositoryImpl {
  List<VendorOrder> ordersToReturn = [];
  bool shouldThrowOnMarkReady = false;
  bool shouldThrowOnMarkPreparing = false;
  bool shouldThrowOnFetch = false;
  bool shouldThrowNetworkErrorOnFetch = false;

  int fetchCallCount = 0;
  int markReadyCallCount = 0;
  int markPreparingCallCount = 0;
  String? lastReadyUuid;
  String? lastPreparingUuid;

  /// When set, [markReady] blocks until this completes, so a test can hold a
  /// request "in flight" and control exactly when it resolves.
  Completer<void>? markReadyGate;

  /// When set, [markPreparing] blocks until this completes, so a test can hold
  /// a request "in flight" and control exactly when it resolves.
  Completer<void>? markPreparingGate;

  /// When set, [fetchInProgressOrders] blocks until this completes, so a
  /// test can inspect the mid-load (skeleton) state.
  Completer<void>? fetchGate;

  @override
  Future<List<VendorOrder>> fetchInProgressOrders() async {
    fetchCallCount++;
    if (fetchGate != null) {
      await fetchGate!.future;
    }
    if (shouldThrowNetworkErrorOnFetch) {
      throw const VendorOrdersException.transportFailure();
    }
    if (shouldThrowOnFetch) {
      throw const VendorOrdersException();
    }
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
  Future<void> markPreparing(String uuid) async {
    markPreparingCallCount++;
    if (markPreparingGate != null) {
      await markPreparingGate!.future;
    }
    if (shouldThrowOnMarkPreparing) {
      throw const VendorOrdersException();
    }
    lastPreparingUuid = uuid;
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

/// The order number is rendered via a raw `RichText` (label + value spans),
/// not a `Text` widget, so `find.text` never matches it.
Finder _orderNumberShowing(String substring) {
  return find.byWidgetPredicate(
    (widget) =>
        widget is RichText && widget.text.toPlainText().contains(substring),
  );
}

void main() {
  testWidgets(
    'shows a skeletonized placeholder list while the initial load is in '
    'flight, replaced by the real data once it resolves',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')]
        ..fetchGate = Completer<void>();

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pump();

      expect(
        tester
            .widget<SkeletonizerScope>(find.byType(SkeletonizerScope))
            .enabled,
        isTrue,
      );
      expect(find.byType(InPreparationOrderCard), findsWidgets);

      repository.fetchGate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(SkeletonizerScope), findsNothing);
      expect(_orderNumberShowing('#order-1'), findsOneWidget);
    },
  );

  testWidgets(
    'marking an order ready flips its card to the courier-waiting state '
    'locally without refetching the list',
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
      // Still a single fetch — the status flip must be a local update, not a
      // full network refetch of the whole list.
      expect(repository.fetchCallCount, 1);
      // A ready order now waits for the courier: the button flips to the
      // waiting label and the order stays put in the in-preparation list.
      expect(find.text('Waiting for the courier to arrive...'), findsOneWidget);
      expect(find.text('Ready For Delivery'), findsNothing);
      expect(_orderNumberShowing('#order-1'), findsOneWidget);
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

  testWidgets('a failed mark-ready leaves the card in its original state', (
    tester,
  ) async {
    final repository = FakeVendorOrdersRepository()
      ..ordersToReturn = [_order('order-1')]
      ..shouldThrowOnMarkReady = true;

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ready For Delivery'));
    await tester.pumpAndSettle();

    expect(find.text('Ready For Delivery'), findsOneWidget);
    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'shows the network-specific message for a transport failure, not the '
    'generic one',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..shouldThrowNetworkErrorOnFetch = true;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Unable to load your orders. Please check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Something went wrong. Please try again.'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'shows the generic message, not the network one, for a non-network failure',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..shouldThrowOnFetch = true;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Unable to load your orders. Please check your connection and try again.',
        ),
        findsNothing,
      );
    },
  );

  group('background polling (stopgap for the missing push channel)', () {
    testWidgets(
      'an order newly accepted elsewhere appears without any user action',
      (tester) async {
        final repository = FakeVendorOrdersRepository()
          ..ordersToReturn = [_order('order-1')];

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();
        expect(_orderNumberShowing('#order-2'), findsNothing);

        repository.ordersToReturn = [_order('order-1'), _order('order-2')];
        await tester.pump(const Duration(seconds: 20));
        await tester.pumpAndSettle();

        expect(_orderNumberShowing('#order-1'), findsOneWidget);
        expect(_orderNumberShowing('#order-2'), findsOneWidget);
      },
    );

    testWidgets(
      'an order a driver has since picked up is dropped without disturbing the rest',
      (tester) async {
        final repository = FakeVendorOrdersRepository()
          ..ordersToReturn = [_order('order-1'), _order('order-2')];

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();

        // order-1 moved on to on_the_way — no longer "in progress".
        repository.ordersToReturn = [_order('order-2')];
        await tester.pump(const Duration(seconds: 20));
        await tester.pumpAndSettle();

        expect(_orderNumberShowing('#order-1'), findsNothing);
        expect(_orderNumberShowing('#order-2'), findsOneWidget);
      },
    );

    testWidgets('never removes a card whose mark-ready is still in flight', (
      tester,
    ) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')]
        ..markReadyGate = Completer<void>();

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ready For Delivery'));
      await tester.pump();

      repository.ordersToReturn = [];
      await tester.pump(const Duration(seconds: 20));

      expect(_orderNumberShowing('#order-1'), findsOneWidget);

      repository.markReadyGate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('stops polling while the app is backgrounded and catches up '
        'immediately on resume instead of waiting for the next tick', (
      tester,
    ) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(const Duration(seconds: 20));
      expect(repository.fetchCallCount, 1);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(repository.fetchCallCount, 2);
    });
  });
}
