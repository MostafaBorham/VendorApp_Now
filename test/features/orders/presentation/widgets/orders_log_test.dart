import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/vendor_order_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/vendor_order.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/vendor_orders_page.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_log_card.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_log.dart';
import 'package:skeletonizer/skeletonizer.dart';

VendorOrder _order(String uuid, {required String status}) {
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
  /// Orders returned for page 1 — all a single-page test needs.
  List<VendorOrder> ordersToReturn = [];

  /// Orders for any page beyond the first, keyed by page number — only
  /// pagination-specific tests need this.
  Map<int, List<VendorOrder>> extraPages = {};

  /// Total pages the backend reports. Defaults to 1 (nothing more to page
  /// through), matching every pre-existing single-page test unchanged.
  int lastPage = 1;

  bool shouldThrowOnFetch = false;
  bool shouldThrowNetworkError = false;
  int fetchCallCount = 0;
  final List<int> requestedPages = [];

  /// When set, [fetchOrdersLogPage] blocks until this completes, so a test
  /// can inspect the mid-load (skeleton) state.
  Completer<void>? fetchGate;
  final Map<int, Completer<void>> fetchGatesByPage = {};

  @override
  Future<VendorOrdersPage> fetchOrdersLogPage({required int page}) async {
    fetchCallCount++;
    requestedPages.add(page);
    final pageGate = fetchGatesByPage[page];
    if (pageGate != null) {
      await pageGate.future;
    } else if (fetchGate != null) {
      await fetchGate!.future;
    }
    if (shouldThrowNetworkError) {
      throw const VendorOrdersException.transportFailure();
    }
    if (shouldThrowOnFetch) {
      throw const VendorOrdersException();
    }
    final orders = page == 1
        ? ordersToReturn
        : (extraPages[page] ?? const <VendorOrder>[]);
    return VendorOrdersPage(orders: orders, hasMore: page < lastPage);
  }

  @override
  void dispose() {}
}

Finder _orderNumberShowing(String substring) {
  return find.byWidgetPredicate(
    (widget) =>
        widget is RichText && widget.text.toPlainText().contains(substring),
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
        tester
            .widget<SkeletonizerScope>(find.byType(SkeletonizerScope))
            .enabled,
        isTrue,
      );
      expect(find.byType(OrderLogCard), findsWidgets);

      repository.fetchGate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(SkeletonizerScope), findsNothing);
      expect(_orderNumberShowing('#order-1'), findsOneWidget);
    },
  );

  testWidgets('fetches and shows history orders on initial load', (
    tester,
  ) async {
    final repository = FakeVendorOrdersRepository()
      ..ordersToReturn = [_order('order-1', status: 'delivered')];

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(_orderNumberShowing('#order-1'), findsOneWidget);
    expect(repository.fetchCallCount, 1);
  });

  testWidgets('shows the empty state when there is no order history', (
    tester,
  ) async {
    final repository = FakeVendorOrdersRepository();

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(find.text('No orders logged yet.'), findsOneWidget);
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
      repository.ordersToReturn = [_order('order-1', status: 'delivered')];
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(_orderNumberShowing('#order-1'), findsOneWidget);
      expect(repository.fetchCallCount, 2);
    },
  );

  group('pagination (the log only ever grows, so it pages on demand)', () {
    testWidgets(
      'loads the next page only once the vendor scrolls near the bottom',
      (tester) async {
        final page1 = List.generate(
          10,
          (i) => _order('order-$i', status: 'delivered'),
        );
        final repository = FakeVendorOrdersRepository()
          ..ordersToReturn = page1
          ..extraPages = {
            2: [_order('order-extra', status: 'delivered')],
          }
          ..lastPage = 2;

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();

        // Only the first page was ever requested — nothing scrolled yet.
        expect(repository.requestedPages, [1]);
        expect(_orderNumberShowing('#order-extra'), findsNothing);

        await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
        await tester.pumpAndSettle();

        expect(repository.requestedPages, [1, 2]);
        expect(_orderNumberShowing('#order-extra'), findsOneWidget);
      },
    );

    testWidgets(
      'never requests another page once the backend reports none left',
      (tester) async {
        final page1 = List.generate(
          10,
          (i) => _order('order-$i', status: 'delivered'),
        );
        final repository = FakeVendorOrdersRepository()
          ..ordersToReturn = page1
          ..lastPage = 1;

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();

        await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
        await tester.pumpAndSettle();

        // Scrolling to the very end of a fully-loaded, single-page list must
        // not trigger a second, pointless request.
        expect(repository.requestedPages, [1]);
      },
    );

    testWidgets(
      'a page-2 failure is quiet — the list stays as-is, ready to retry on '
      'the next scroll rather than showing a full error state',
      (tester) async {
        final page1 = List.generate(
          10,
          (i) => _order('order-$i', status: 'delivered'),
        );
        final repository = FakeVendorOrdersRepository()
          ..ordersToReturn = page1
          ..lastPage = 2
          ..shouldThrowOnFetch = false;

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();

        repository.shouldThrowOnFetch = true;
        await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
        await tester.pumpAndSettle();
        expect(_orderNumberShowing('#order-9'), findsOneWidget);
        expect(find.text("Couldn't Load Orders"), findsNothing);
      },
    );

    testWidgets(
      'ignores an older page-2 response that finishes after a fresh reload',
      (tester) async {
        final page1 = List.generate(
          10,
          (i) => _order('order-$i', status: 'delivered'),
        );
        final repository = FakeVendorOrdersRepository()
          ..ordersToReturn = page1
          ..extraPages = {
            2: [_order('stale-page-2', status: 'delivered')],
          }
          ..lastPage = 2;

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();

        final stalePage2Gate = Completer<void>();
        repository.fetchGatesByPage[2] = stalePage2Gate;

        await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
        await tester.pump();

        repository.ordersToReturn = [
          _order('fresh-page-1', status: 'delivered'),
        ];
        tester
            .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
            .show();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        stalePage2Gate.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(repository.requestedPages, [1, 2, 1]);
        expect(_orderNumberShowing('#fresh-page-1'), findsOneWidget);
        expect(_orderNumberShowing('#stale-page-2'), findsNothing);
      },
    );
  });

  testWidgets(
    'shows the network-specific message for a transport failure, not the '
    'generic one',
    (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..shouldThrowNetworkError = true;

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

  group('status badge', () {
    testWidgets('a delivered order is badged Completed', (tester) async {
      final repository = FakeVendorOrdersRepository()
        ..ordersToReturn = [_order('order-1', status: 'delivered')];

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(find.text('Completed'), findsOneWidget);
    });

    testWidgets('a rejected order is badged Rejected, not Completed', (
      tester,
    ) async {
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
