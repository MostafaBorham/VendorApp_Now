import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/contracts/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';

class _StubSessionStore implements VendorSessionStore {
  _StubSessionStore({this.token});

  String? token;

  @override
  Future<void> deleteDashboardSession() async {}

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
  Future<void> storeFcmDeviceToken(String token) async {}

  @override
  Future<String?> storedFcmDeviceTokenOrNull() async => null;

  @override
  Future<void> clearFcmDeviceToken() async {}
}

Map<String, dynamic> _orderJson(String uuid) => {
  'uuid': uuid,
  'order_number': uuid,
  'status': 'pending',
  'items': [],
};

http.Response _pageResponse(
  List<String> uuids, {
  required int currentPage,
  required int lastPage,
}) {
  return http.Response(
    jsonEncode({
      'success': true,
      'data': {
        'orders': uuids.map(_orderJson).toList(),
        'pagination': {'current_page': currentPage, 'last_page': lastPage},
      },
    }),
    200,
  );
}

void main() {
  group('VendorOrdersRepositoryImpl.fetchPendingOrders', () {
    test('requests status=pending with the stored bearer token', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/vendor/orders');
          expect(request.url.queryParameters['status'], 'pending');
          expect(request.headers['Authorization'], 'Bearer vendor-token');
          return _pageResponse(['o1'], currentPage: 1, lastPage: 1);
        }),
      );

      final orders = await repository.fetchPendingOrders();

      expect(orders.map((o) => o.uuid), ['o1']);
    });

    test('fetches every reported page and preserves page order', () async {
      var requestCount = 0;
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          requestCount++;
          final page = int.parse(request.url.queryParameters['page']!);
          return _pageResponse(['o$page'], currentPage: page, lastPage: 3);
        }),
      );

      final orders = await repository.fetchPendingOrders();

      // Page 1 tells us there are 3 pages; pages 2 and 3 are then fetched.
      expect(requestCount, 3);
      expect(orders.map((o) => o.uuid), ['o1', 'o2', 'o3']);
    });

    test(
      'throws without calling the backend when there is no stored token',
      () async {
        final repository = VendorOrdersRepositoryImpl(
          localStorage: _StubSessionStore(token: null),
          client: MockClient((request) async {
            fail('should not reach the network without a token');
          }),
        );

        await expectLater(
          repository.fetchPendingOrders(),
          throwsA(isA<VendorOrdersException>()),
        );
      },
    );

    test('throws and signals session expiry on a 401 response', () async {
      final initialTicks = SessionExpiryBus.ticks.value;
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'expired-token'),
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({'message': 'Unauthenticated.'}),
            401,
          );
        }),
      );

      await expectLater(
        repository.fetchPendingOrders(),
        throwsA(isA<VendorOrdersException>()),
      );
      expect(SessionExpiryBus.ticks.value, initialTicks + 1);
    });

    test('throws when the backend returns a non-success status', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          return http.Response(jsonEncode({'message': 'Server error'}), 500);
        }),
      );

      await expectLater(
        repository.fetchPendingOrders(),
        throwsA(isA<VendorOrdersException>()),
      );
    });

    test('caps concurrent pagination at maxPages when the backend reports '
        'an unbounded page count', () async {
      var requestCount = 0;
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          requestCount++;
          final page = int.parse(request.url.queryParameters['page']!);
          // A misbehaving backend that reports far more pages than exist.
          return _pageResponse(['o$page'], currentPage: page, lastPage: 100);
        }),
      );

      final orders = await repository.fetchPendingOrders();

      expect(requestCount, VendorOrdersRepositoryImpl.maxPages);
      expect(orders.length, VendorOrdersRepositoryImpl.maxPages);
    });
  });

  group('VendorOrdersRepositoryImpl multi-status feeds', () {
    test('fetchInProgressOrders requests accepted,preparing,ready', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          expect(
            request.url.queryParameters['statuses'],
            'accepted,preparing,ready',
          );
          expect(request.url.queryParameters.containsKey('status'), isFalse);
          return _pageResponse([], currentPage: 1, lastPage: 1);
        }),
      );

      await repository.fetchInProgressOrders();
    });

    test('fetchInProgressOrdersPage requests the given page and per_page', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          expect(
            request.url.queryParameters['statuses'],
            'accepted,preparing,ready',
          );
          expect(request.url.queryParameters['page'], '2');
          expect(request.url.queryParameters['per_page'], '30');
          return _pageResponse(['o1'], currentPage: 2, lastPage: 5);
        }),
      );

      final page = await repository.fetchInProgressOrdersPage(
        page: 2,
        perPage: 30,
      );

      expect(page.orders.single.uuid, 'o1');
      expect(page.hasMore, isTrue);
    });

    test(
      'fetchOrdersLogPage requests rejected,cancelled,on_the_way,delivered',
      () async {
        final repository = VendorOrdersRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient((request) async {
            expect(
              request.url.queryParameters['statuses'],
              'rejected,cancelled,on_the_way,delivered',
            );
            return _pageResponse([], currentPage: 1, lastPage: 1);
          }),
        );

        await repository.fetchOrdersLogPage(page: 1);
      },
    );
  });

  group('VendorOrdersRepositoryImpl.fetchOrdersLogPage', () {
    test(
      'requests the given page and reports hasMore from the pagination block',
      () async {
        final repository = VendorOrdersRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient((request) async {
            expect(request.url.queryParameters['page'], '2');
            return _pageResponse(['order-2'], currentPage: 2, lastPage: 3);
          }),
        );

        final result = await repository.fetchOrdersLogPage(page: 2);

        expect(result.orders, hasLength(1));
        expect(result.orders.single.uuid, 'order-2');
        expect(result.hasMore, isTrue);
      },
    );

    test('hasMore is false once currentPage reaches lastPage', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          return _pageResponse([], currentPage: 3, lastPage: 3);
        }),
      );

      final result = await repository.fetchOrdersLogPage(page: 3);

      expect(result.hasMore, isFalse);
    });

    test(
      'does not aggregate further pages itself — only the requested page is fetched',
      () async {
        var requestCount = 0;
        final repository = VendorOrdersRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient((request) async {
            requestCount++;
            return _pageResponse([], currentPage: 1, lastPage: 5);
          }),
        );

        await repository.fetchOrdersLogPage(page: 1);

        expect(requestCount, 1);
      },
    );
  });

  group('VendorOrdersRepositoryImpl status-update actions', () {
    test('acceptOrder PUTs status=preparing to the order', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          expect(request.method, 'PUT');
          expect(request.url.path, '/api/v1/vendor/orders/order-1/status');
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['status'], 'preparing');
          expect(body.containsKey('reason'), isFalse);
          return http.Response(jsonEncode({'success': true}), 200);
        }),
      );

      await repository.acceptOrder('order-1');
    });

    test('rejectOrder sends the reason when provided', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['status'], 'rejected');
          expect(body['reason'], 'Out of stock');
          return http.Response(jsonEncode({'success': true}), 200);
        }),
      );

      await repository.rejectOrder('order-1', 'Out of stock');
    });

    test('rejectOrder omits reason entirely when null', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body.containsKey('reason'), isFalse);
          return http.Response(jsonEncode({'success': true}), 200);
        }),
      );

      await repository.rejectOrder('order-1', null);
    });

    test('markReady PUTs status=ready', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['status'], 'ready');
          return http.Response(jsonEncode({'success': true}), 200);
        }),
      );

      await repository.markReady('order-1');
    });

    test('markPreparing PUTs status=preparing', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['status'], 'preparing');
          return http.Response(jsonEncode({'success': true}), 200);
        }),
      );

      await repository.markPreparing('order-1');
    });

    test('throws and signals session expiry on a 401 response', () async {
      final initialTicks = SessionExpiryBus.ticks.value;
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'expired-token'),
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({'message': 'Unauthenticated.'}),
            401,
          );
        }),
      );

      await expectLater(
        repository.acceptOrder('order-1'),
        throwsA(isA<VendorOrdersException>()),
      );
      expect(SessionExpiryBus.ticks.value, initialTicks + 1);
    });

    test('throws when the backend rejects the transition', () async {
      final repository = VendorOrdersRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'message':
                  'Cannot change order status from "delivered" to "accepted".',
            }),
            400,
          );
        }),
      );

      await expectLater(
        repository.acceptOrder('order-1'),
        throwsA(isA<VendorOrdersException>()),
      );
    });

    test(
      'throws without calling the backend when there is no stored token',
      () async {
        final repository = VendorOrdersRepositoryImpl(
          localStorage: _StubSessionStore(token: null),
          client: MockClient((request) async {
            fail('should not reach the network without a token');
          }),
        );

        await expectLater(
          repository.acceptOrder('order-1'),
          throwsA(isA<VendorOrdersException>()),
        );
      },
    );
  });

  group('VendorOrdersRepositoryImpl order details endpoints', () {
    test(
      'fetchOrder throws on backend failure instead of returning null',
      () async {
        final repository = VendorOrdersRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient(
            (request) async =>
                http.Response(jsonEncode({'message': 'Server error'}), 500),
          ),
        );

        await expectLater(
          repository.fetchOrder('order-1'),
          throwsA(
            isA<VendorOrdersException>().having(
              (e) => e.kind,
              'kind',
              VendorOrdersFailureKind.server,
            ),
          ),
        );
      },
    );

    test(
      'fetchOrder throws a server-classified exception when a 200 response has an invalid order shape',
      () async {
        final repository = VendorOrdersRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient(
            (request) async => http.Response(
              jsonEncode({
                'success': true,
                'data': {'order': []},
              }),
              200,
            ),
          ),
        );

        await expectLater(
          repository.fetchOrder('order-1'),
          throwsA(
            isA<VendorOrdersException>()
                .having((e) => e.message, 'message', 'Invalid order response.')
                .having((e) => e.kind, 'kind', VendorOrdersFailureKind.server),
          ),
        );
      },
    );

    test(
      'fetchTimeline throws on backend failure instead of returning an empty list',
      () async {
        final repository = VendorOrdersRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient(
            (request) async =>
                http.Response(jsonEncode({'message': 'Server error'}), 500),
          ),
        );

        await expectLater(
          repository.fetchTimeline('order-1'),
          throwsA(
            isA<VendorOrdersException>().having(
              (e) => e.kind,
              'kind',
              VendorOrdersFailureKind.server,
            ),
          ),
        );
      },
    );

    test(
      'fetchTimeline throws a server-classified exception when a 200 response has an invalid timeline shape',
      () async {
        final repository = VendorOrdersRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient(
            (request) async => http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'timeline': {'unexpected': true},
                },
              }),
              200,
            ),
          ),
        );

        await expectLater(
          repository.fetchTimeline('order-1'),
          throwsA(
            isA<VendorOrdersException>()
                .having(
                  (e) => e.message,
                  'message',
                  'Invalid order timeline response.',
                )
                .having((e) => e.kind, 'kind', VendorOrdersFailureKind.server),
          ),
        );
      },
    );
  });
}
