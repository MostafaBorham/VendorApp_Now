import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/contracts/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/order_timeline_entry.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/screens/order_details_screen.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';

class FakeVendorOrdersRepository extends VendorOrdersRepositoryImpl {
  List<OrderTimelineEntry> timelineToReturn = [];
  int fetchTimelineCallCount = 0;

  @override
  Future<List<OrderTimelineEntry>> fetchTimeline(String uuid) async {
    fetchTimelineCallCount++;
    return timelineToReturn;
  }

  @override
  void dispose() {}
}

class FakeVendorSessionStore implements VendorSessionStore {
  FakeVendorSessionStore({this.token});

  final String? token;

  @override
  Future<String?> getClientToken() async => token;

  @override
  Future<String?> getDashboardActorType() async => 'vendor';

  @override
  Future<void> storeDashboardSession({
    required String token,
    required String actorType,
  }) async {}

  @override
  Future<void> deleteDashboardSession() async {}

  @override
  Future<void> storeFcmDeviceToken(String token) async {}

  @override
  Future<String?> storedFcmDeviceTokenOrNull() async => null;

  @override
  Future<void> clearFcmDeviceToken() async {}
}

OrderModel _order({required String status, bool withSummary = true}) {
  return OrderModel(
    uuid: 'order-1',
    status: status,
    orderNumber: 'order-1',
    location: 'Riyadh',
    total: 130,
    items: const [OrderLineItem(name: 'Widget', quantity: 1, price: 100)],
    summary: withSummary
        ? const OrderSummary(subtotal: 100, delivery: 15, vat: 15, total: 130)
        : null,
  );
}

Widget _buildTestable(
  OrderModel order,
  FakeVendorOrdersRepository repository, {
  bool inPreparation = false,
  bool waitingForCourier = false,
  VendorSessionStore? sessionStore,
}) {
  return ProviderScope(
    overrides: [
      sessionStoreProvider.overrideWith(
        (ref) => sessionStore ?? FakeVendorSessionStore(),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: OrderDetailsScreen(
        order: order,
        inPreparation: inPreparation,
        waitingForCourier: waitingForCourier,
        repository: repository,
      ),
    ),
  );
}

void main() {
  testWidgets('a brand-new pending order never fetches or shows a timeline', (
    tester,
  ) async {
    final repository = FakeVendorOrdersRepository();

    await tester.pumpWidget(
      _buildTestable(_order(status: 'pending'), repository),
    );
    await tester.pumpAndSettle();

    expect(repository.fetchTimelineCallCount, 0);
    expect(find.text('Order Tracking'), findsNothing);
  });

  testWidgets('an accepted order fetches and renders its tracking timeline', (
    tester,
  ) async {
    final repository = FakeVendorOrdersRepository()
      ..timelineToReturn = [
        OrderTimelineEntry(
          status: 'pending',
          occurredAt: DateTime(2026, 1, 1, 10),
        ),
        OrderTimelineEntry(
          status: 'accepted',
          occurredAt: DateTime(2026, 1, 1, 10, 5),
        ),
      ];

    await tester.pumpWidget(
      _buildTestable(_order(status: 'accepted'), repository),
    );
    await tester.pumpAndSettle();

    expect(repository.fetchTimelineCallCount, 1);
    expect(find.text('Order Tracking'), findsOneWidget);
    expect(find.text('Order placed'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
  });

  testWidgets(
    'an order with no timeline history yet shows no tracking section',
    (tester) async {
      final repository = FakeVendorOrdersRepository();

      await tester.pumpWidget(
        _buildTestable(_order(status: 'accepted'), repository),
      );
      await tester.pumpAndSettle();

      expect(repository.fetchTimelineCallCount, 1);
      expect(find.text('Order Tracking'), findsNothing);
    },
  );

  testWidgets('tapping Approval pops with the approved decision', (
    tester,
  ) async {
    final repository = FakeVendorOrdersRepository();
    OrderDecision? capturedDecision;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              capturedDecision = await Navigator.of(context)
                  .push<OrderDecision>(
                    MaterialPageRoute(
                      builder: (_) => ProviderScope(
                        overrides: [
                          sessionStoreProvider.overrideWith(
                            (ref) => FakeVendorSessionStore(),
                          ),
                        ],
                        child: OrderDetailsScreen(
                          order: _order(status: 'pending'),
                          repository: repository,
                        ),
                      ),
                    ),
                  );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(capturedDecision, OrderDecision.approved);
  });

  testWidgets('the ready-for-delivery action is shown while in preparation', (
    tester,
  ) async {
    final repository = FakeVendorOrdersRepository();

    await tester.pumpWidget(
      _buildTestable(
        _order(status: 'preparing'),
        repository,
        inPreparation: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ready For Delivery'), findsOneWidget);
    expect(find.text('Approve'), findsNothing);
  });

  group('line item images', () {
    OrderModel orderWithItem(OrderLineItem item) {
      return OrderModel(
        uuid: 'order-1',
        status: 'pending',
        orderNumber: 'order-1',
        location: 'Riyadh',
        total: 130,
        items: [item],
      );
    }

    testWidgets('shows the placeholder icon when the item has no image', (
      tester,
    ) async {
      final repository = FakeVendorOrdersRepository();

      await tester.pumpWidget(
        _buildTestable(
          orderWithItem(
            const OrderLineItem(name: 'Widget', quantity: 1, price: 100),
          ),
          repository,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate((w) => w is Image && w.image is AssetImage),
        findsOneWidget,
      );
      expect(find.byType(CachedNetworkImage), findsNothing);
    });

    testWidgets(
      'renders a CachedNetworkImage with the auth token when the item has an image',
      (tester) async {
        final repository = FakeVendorOrdersRepository();

        await tester.pumpWidget(
          _buildTestable(
            orderWithItem(
              const OrderLineItem(
                name: 'Widget',
                quantity: 1,
                price: 100,
                imageUrl: 'https://cdn.example.com/widget.png',
              ),
            ),
            repository,
            sessionStore: FakeVendorSessionStore(token: 'test-token'),
          ),
        );
        await tester.pump();

        final image = tester.widget<CachedNetworkImage>(
          find.byType(CachedNetworkImage),
        );
        expect(image.imageUrl, 'https://cdn.example.com/widget.png');
        expect(image.httpHeaders, {'Authorization': 'Bearer test-token'});
      },
    );
  });
}
