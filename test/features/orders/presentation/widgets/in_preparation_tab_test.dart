import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/vendor_orders_page.dart';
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

/// Fakes a real paginated backend: [allOrders] is the full server-side list and
/// each request slices it by `page` / `perPage`, so an auto-refresh that asks
/// for page 1 with a large `perPage` gets every loaded page back in one shot.
class FakeVendorOrdersRepository extends VendorOrdersRepositoryImpl {
  List<VendorOrder> allOrders = [];

  bool shouldThrowOnMarkReady = false;
  bool shouldThrowOnMarkPreparing = false;
  bool shouldThrowOnFetch = false;
  bool shouldThrowNetworkErrorOnFetch = false;

  int fetchCallCount = 0;
  int markReadyCallCount = 0;
  int markPreparingCallCount = 0;
  String? lastReadyUuid;
  String? lastPreparingUuid;
  final List<int> requestedPages = [];
  final List<int?> requestedPerPage = [];

  /// When set, [markReady] blocks until this completes.
  Completer<void>? markReadyGate;

  /// When set, [markPreparing] blocks until this completes.
  Completer<void>? markPreparingGate;

  /// When set, [fetchInProgressOrdersPage] blocks until this completes, so a
  /// test can inspect the mid-load (skeleton) state.
  Completer<void>? fetchGate;

  static const int _defaultPerPage = 50;

  @override
  Future<VendorOrdersPage> fetchInProgressOrdersPage({
    required int page,
    int? perPage,
  }) async {
    fetchCallCount++;
    requestedPages.add(page);
    requestedPerPage.add(perPage);
    if (fetchGate != null) {
      await fetchGate!.future;
    }
    if (shouldThrowNetworkErrorOnFetch) {
      throw const VendorOrdersException.transportFailure();
    }
    if (shouldThrowOnFetch) {
      throw const VendorOrdersException();
    }

    final size = perPage ?? _defaultPerPage;
    final start = (page - 1) * size;
    final slice = start >= allOrders.length
        ? const <VendorOrder>[]
        : allOrders.sublist(start, (start + size).clamp(0, allOrders.length));
    final total = allOrders.length;
    final lastPage = total == 0 ? 1 : ((total + size - 1) ~/ size);
    return VendorOrdersPage(
      orders: slice,
      hasMore: page < lastPage,
      lastPage: lastPage,
      total: total,
    );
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

Widget _buildTestable(
  FakeVendorOrdersRepository repository, {
  bool isActive = true,
}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: InPreparationTab(repository: repository, isActive: isActive),
    ),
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
        ..allOrders = [_order('order-1')]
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
    'opens with a single fetch — becoming active does not trigger a second '
    'load (the 20s timer owns refreshes from then on)',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..allOrders = [_order('order-1')];

      await tester.pumpWidget(_buildTestable(repository, isActive: false));
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 1);

      await tester.pumpWidget(_buildTestable(repository, isActive: true));
      await tester.pumpAndSettle();

      // Still one fetch: activation must not fire an extra request.
      expect(repository.fetchCallCount, 1);
      expect(repository.requestedPages, [1]);
    },
  );

  testWidgets(
    'marking an order ready flips its card to the courier-waiting state '
    'locally without refetching the list',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..allOrders = [_order('order-1')];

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
        ..allOrders = [_order('order-1')]
        ..markReadyGate = gate;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      final readyButton = find.byType(PrimaryActionButton);

      await tester.tap(readyButton);
      await tester.pump();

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
      ..allOrders = [_order('order-1')]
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

  group('pagination', () {
    testWidgets('loads only the first page (per_page 10) on entry', (
      tester,
    ) async {
      final repository = FakeVendorOrdersRepository()
        ..allOrders = [
          ...List.generate(10, (i) => _order('order-$i')),
          _order('order-extra'),
        ];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(repository.requestedPages, [1]);
      expect(repository.requestedPerPage, [10]);
      expect(_orderNumberShowing('#order-extra'), findsNothing);
    });

    testWidgets('loads the next page once the vendor scrolls near the bottom', (
      tester,
    ) async {
      final repository = FakeVendorOrdersRepository()
        ..allOrders = [
          ...List.generate(10, (i) => _order('order-$i')),
          _order('order-extra'),
        ];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
      await tester.pumpAndSettle();

      expect(repository.requestedPages, [1, 2]);
      expect(_orderNumberShowing('#order-extra'), findsOneWidget);
    });

    testWidgets('never requests another page once the backend reports none '
        'left', (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..allOrders = List.generate(10, (i) => _order('order-$i'));

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
      await tester.pumpAndSettle();

      expect(repository.requestedPages, [1]);
    });
  });

  group('auto-refresh', () {
    testWidgets('re-pulls every loaded page in a single request after 20s '
        '(per_page = loadedPages * 10)', (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..allOrders = List.generate(15, (i) => _order('order-$i'));

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      // Scroll to pull the second page in.
      await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
      await tester.pumpAndSettle();
      expect(repository.requestedPages, [1, 2]);
      expect(repository.requestedPerPage, [10, 10]);

      // 20s later a single request covers both loaded pages.
      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();

      expect(repository.requestedPages, [1, 2, 1]);
      expect(repository.requestedPerPage, [10, 10, 20]);
    });

    testWidgets('keeps ticking every 20s while the view is open', (
      tester,
    ) async {
      final repository = FakeVendorOrdersRepository()
        ..allOrders = [_order('order-1')];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 1);

      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 2);

      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 3);
    });

    testWidgets('does not start until the tab is first opened', (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..allOrders = [_order('order-1')];

      await tester.pumpWidget(_buildTestable(repository, isActive: false));
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 1); // initial load only

      // Never activated: the 20s timer never starts, so no auto-refresh.
      await tester.pump(const Duration(seconds: 60));
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 1);
    });

    testWidgets('pull-to-refresh resets the 20s countdown', (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..allOrders = [_order('order-1')];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 1);

      // 15s in (original tick would be at 20s), pull to refresh (fetch #2) and
      // reset the countdown so the next tick is 20s from *now*.
      await tester.pump(const Duration(seconds: 15));
      tester
          .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
          .show();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 2);

      // Reaching the original 20s mark fires nothing — it was reset.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 2);

      // Past the reset point the auto-refresh fires again.
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();
      expect(repository.fetchCallCount, 3);
      expect(repository.requestedPages.last, 1);
      expect(repository.requestedPerPage.last, 10);
    });
  });
}
