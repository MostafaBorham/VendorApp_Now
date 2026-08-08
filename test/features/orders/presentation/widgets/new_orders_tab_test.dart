import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/new_order_card.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/new_orders_tab.dart';
import 'package:skeletonizer/skeletonizer.dart';

VendorOrder _order(String uuid) {
  return VendorOrderMapper.fromMap({
    'uuid': uuid,
    'order_number': uuid,
    'status': 'pending',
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
  bool shouldThrowOnFetch = false;
  bool shouldThrowNetworkErrorOnFetch = false;
  bool shouldThrowOnAccept = false;
  bool shouldThrowOnReject = false;

  int fetchCallCount = 0;
  int acceptCallCount = 0;
  String? lastAcceptedUuid;
  String? lastRejectedUuid;
  String? lastRejectReason;

  /// When set, [acceptOrder] blocks until this completes, so a test can hold
  /// a request "in flight" and control exactly when it resolves.
  Completer<void>? acceptGate;

  /// When set, [fetchPendingOrders] blocks until this completes, so a test
  /// can inspect the mid-load (skeleton) state.
  Completer<void>? fetchGate;

  @override
  Future<List<VendorOrder>> fetchPendingOrders() async {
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
  Future<void> acceptOrder(String uuid) async {
    acceptCallCount++;
    if (acceptGate != null) {
      await acceptGate!.future;
    }
    if (shouldThrowOnAccept) {
      throw const VendorOrdersException();
    }
    lastAcceptedUuid = uuid;
  }

  @override
  Future<void> rejectOrder(String uuid, String? reason) async {
    if (shouldThrowOnReject) {
      throw const VendorOrdersException();
    }
    lastRejectedUuid = uuid;
    lastRejectReason = reason;
  }

  @override
  void dispose() {}
}

/// The order number is rendered via a raw `RichText` (two concatenated
/// spans: label + value), not a `Text` widget, so `find.text`/
/// `find.textContaining` — which only inspect `Text`/`EditableText` widgets —
/// never match it. This checks the RichText's combined plain text instead.
Finder _orderNumberShowing(String substring) {
  return find.byWidgetPredicate(
    (widget) =>
        widget is RichText && widget.text.toPlainText().contains(substring),
  );
}

Widget _buildTestable(FakeVendorOrdersRepository repository) {
  // ProviderScope is required because the tab resolves its OrdersFlowCoordinator
  // from `ordersFlowCoordinatorProvider`; the repository stays injected directly.
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(body: NewOrdersTab(repository: repository)),
    ),
  );
}

void main() {
  testWidgets('fetches and shows pending orders on initial load', (
    tester,
  ) async {
    final repository = FakeVendorOrdersRepository()
      ..ordersToReturn = [_order('order-1')];

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(_orderNumberShowing('#order-1'), findsOneWidget);
    expect(repository.fetchCallCount, 1);
  });

  testWidgets(
    'shows a skeletonized placeholder list while the initial load is in '
    'flight, replaced by the real data once it resolves',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')]
        ..fetchGate = Completer<void>();

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pump();

      // Mid-load: a shaded skeleton stands in for the real card layout — no
      // real order data has arrived yet. Skeletonizer itself is abstract
      // (the instantiated widget is a private subclass), so its public
      // SkeletonizerScope is what's actually findable in the tree.
      expect(
        tester
            .widget<SkeletonizerScope>(find.byType(SkeletonizerScope))
            .enabled,
        isTrue,
      );
      // However many placeholder cards actually fit on screen — the exact
      // count depends on viewport/card height, not the behaviour under test.
      expect(find.byType(NewOrderCard), findsWidgets);

      repository.fetchGate!.complete();
      await tester.pumpAndSettle();

      // Once loaded, the skeleton is gone and the real card is showing.
      expect(find.byType(SkeletonizerScope), findsNothing);
      expect(_orderNumberShowing('#order-1'), findsOneWidget);
    },
  );

  testWidgets('shows the empty state when there are no pending orders', (
    tester,
  ) async {
    final repository = FakeVendorOrdersRepository();

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(find.text('No new orders right now.'), findsOneWidget);
  });

  testWidgets(
    'shows an error state with retry when the fetch fails, and retry re-fetches',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..shouldThrowOnFetch = true;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't Load Orders"), findsOneWidget);

      repository.shouldThrowOnFetch = false;
      repository.ordersToReturn = [_order('order-1')];

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(_orderNumberShowing('#order-1'), findsOneWidget);
    },
  );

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

  testWidgets('approving an order calls acceptOrder and removes its card', (
    tester,
  ) async {
    final repository = FakeVendorOrdersRepository()
      ..ordersToReturn = [_order('order-1')];

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(repository.lastAcceptedUuid, 'order-1');
    expect(_orderNumberShowing('#order-1'), findsNothing);
    expect(find.text('No new orders right now.'), findsOneWidget);
  });

  testWidgets(
    'tapping Approve again while the first request is still in flight is ignored',
    (tester) async {
      final gate = Completer<void>();
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')]
        ..acceptGate = gate;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      // Locate the button by type rather than its "Approve" text label: once
      // the request is in flight the label is replaced by a spinner, so a
      // text-based finder would no longer find anything to tap.
      final approveButton = find.byType(PrimaryActionButton);

      await tester.tap(approveButton);
      await tester.pump();

      // Rapid extra taps while the first request hasn't resolved yet.
      await tester.tap(approveButton);
      await tester.tap(approveButton);
      await tester.pump();

      expect(repository.acceptCallCount, 1);

      gate.complete();
      await tester.pumpAndSettle();

      expect(repository.acceptCallCount, 1);
      expect(_orderNumberShowing('#order-1'), findsNothing);
    },
  );

  testWidgets(
    'rejecting an order through the denial sheet calls rejectOrder and removes its card',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reject'));
      await tester.pumpAndSettle();

      // The "Request Denied" sheet is open — confirm with "Denial".
      expect(find.text('Request Denied'), findsOneWidget);
      await tester.tap(find.text('Denial'));
      await tester.pumpAndSettle();

      expect(repository.lastRejectedUuid, 'order-1');
      expect(_orderNumberShowing('#order-1'), findsNothing);
    },
  );

  testWidgets(
    'dismissing the denial sheet via Reversal leaves the order in place',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reject'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reversal'));
      await tester.pumpAndSettle();

      expect(repository.lastRejectedUuid, isNull);
      expect(_orderNumberShowing('#order-1'), findsOneWidget);
    },
  );

  testWidgets(
    'a failed approve keeps the card on screen and surfaces a message',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')]
        ..shouldThrowOnAccept = true;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();

      expect(_orderNumberShowing('#order-1'), findsOneWidget);
      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
    },
  );

  group('background polling (stopgap for the missing push channel)', () {
    testWidgets('a newly arrived order appears without any user action', (
      tester,
    ) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1')];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();
      expect(_orderNumberShowing('#order-2'), findsNothing);

      // A second order arrives server-side; nothing in the UI triggers a
      // refetch — only time passing (the poll timer) should pick it up.
      repository.ordersToReturn = [_order('order-1'), _order('order-2')];
      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();

      expect(_orderNumberShowing('#order-1'), findsOneWidget);
      expect(_orderNumberShowing('#order-2'), findsOneWidget);
    });

    testWidgets(
      'an order accepted/expired elsewhere is dropped without disturbing the rest',
      (tester) async {
        final repository = FakeVendorOrdersRepository()
          ..ordersToReturn = [_order('order-1'), _order('order-2')];

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();

        // order-1 left `pending` on the backend (accepted from another
        // device, or auto-rejected) — only order-2 is still pending.
        repository.ordersToReturn = [_order('order-2')];
        await tester.pump(const Duration(seconds: 20));
        await tester.pumpAndSettle();

        expect(_orderNumberShowing('#order-1'), findsNothing);
        expect(_orderNumberShowing('#order-2'), findsOneWidget);
      },
    );

    testWidgets(
      'never removes a card whose approve/reject is still in flight',
      (tester) async {
        final repository = FakeVendorOrdersRepository()
          ..ordersToReturn = [_order('order-1')]
          ..acceptGate = Completer<void>();

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Approve'));
        await tester.pump();

        // The backend no longer lists it as pending (the accept is mid-flight)
        // — the poll must not race ahead and rip the card out from under the
        // in-progress request.
        repository.ordersToReturn = [];
        await tester.pump(const Duration(seconds: 20));

        expect(_orderNumberShowing('#order-1'), findsOneWidget);

        repository.acceptGate!.complete();
        await tester.pumpAndSettle();
      },
    );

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
