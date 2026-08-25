import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/contracts/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/products/data/repositories/vendor_products_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/exceptions/vendor_products_exception.dart';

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

Map<String, dynamic> _productJson(int id) => {
  'id': id,
  'slug': 'product-$id',
  'name': {'en': 'Product $id'},
  'status': 'published',
  'in_stock': true,
  'primary_image': null,
};

http.Response _pageResponse(
  List<int> ids, {
  required bool hasMore,
  int statusCode = 200,
}) {
  return http.Response(
    jsonEncode({
      'success': true,
      'data': {
        'products': ids.map(_productJson).toList(),
        'pagination': {'has_more': hasMore},
      },
    }),
    statusCode,
  );
}

void main() {
  // The cache backing fetchAllProducts() is static (it has to survive the
  // repository instance being recreated every time the products screen is
  // opened) — reset it before every test so none of them observe another
  // test's cached state.
  setUp(() {
    VendorProductsRepositoryImpl.invalidateCache();
    VendorProductsRepositoryImpl.debugResetCacheTtl();
  });

  group('VendorProductsRepositoryImpl.fetchAllProducts', () {
    test('returns the products and the token used to fetch them', () async {
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/vendor/products');
          expect(request.headers['Authorization'], 'Bearer vendor-token');
          return _pageResponse([1, 2], hasMore: false);
        }),
      );

      final result = await repository.fetchAllProducts();

      expect(result.products.map((p) => p.id), [1, 2]);
      expect(result.token, 'vendor-token');
    });

    test('follows pagination until has_more is false', () async {
      var requestCount = 0;
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          requestCount++;
          final page = int.parse(request.url.queryParameters['page']!);

          if (page == 1) {
            return _pageResponse([1, 2], hasMore: true);
          }

          expect(page, 2);
          return _pageResponse([3], hasMore: false);
        }),
      );

      final result = await repository.fetchAllProducts();

      expect(requestCount, 2);
      expect(result.products.map((p) => p.id), [1, 2, 3]);
    });

    test(
      'throws without calling the backend when there is no stored token',
      () async {
        final repository = VendorProductsRepositoryImpl(
          localStorage: _StubSessionStore(token: null),
          client: MockClient((request) async {
            fail('should not reach the network without a token');
          }),
        );

        await expectLater(
          repository.fetchAllProducts(),
          throwsA(isA<VendorProductsException>()),
        );
      },
    );

    test('throws and signals session expiry on a 401 response', () async {
      final initialTicks = SessionExpiryBus.ticks.value;
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'expired-token'),
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({'message': 'Unauthenticated.'}),
            401,
          );
        }),
      );

      await expectLater(
        repository.fetchAllProducts(),
        throwsA(isA<VendorProductsException>()),
      );
      expect(SessionExpiryBus.ticks.value, initialTicks + 1);
    });

    test('stops after maxPages even if the backend never flips has_more to '
        'false, returning whatever was fetched so far', () async {
      var requestCount = 0;
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          requestCount++;
          final page = int.parse(request.url.queryParameters['page']!);
          // A misbehaving backend that always claims there's more.
          return _pageResponse([page], hasMore: true);
        }),
      );

      final result = await repository.fetchAllProducts();

      expect(requestCount, VendorProductsRepositoryImpl.maxPages);
      expect(result.products.length, VendorProductsRepositoryImpl.maxPages);
    });

    test('throws when the backend returns a non-success status', () async {
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          return http.Response(jsonEncode({'message': 'Server error'}), 500);
        }),
      );

      await expectLater(
        repository.fetchAllProducts(),
        throwsA(isA<VendorProductsException>()),
      );
    });

    test('a second call within the cache TTL is served from cache without '
        'hitting the network again', () async {
      var requestCount = 0;
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          requestCount++;
          return _pageResponse([1], hasMore: false);
        }),
      );

      final first = await repository.fetchAllProducts();
      final second = await repository.fetchAllProducts();

      expect(requestCount, 1);
      expect(second.products.map((p) => p.id), first.products.map((p) => p.id));
    });

    test(
      'a fresh VendorProductsRepositoryImpl instance still sees the cache — it '
      'survives across instances, not just repeated calls on the same one',
      () async {
        var requestCount = 0;
        Future<http.Response> handler(http.Request request) async {
          requestCount++;
          return _pageResponse([1], hasMore: false);
        }

        final first = VendorProductsRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient(handler),
        );
        await first.fetchAllProducts();

        final second = VendorProductsRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient(handler),
        );
        await second.fetchAllProducts();

        expect(requestCount, 1);
      },
    );

    test('forceRefresh bypasses a fresh cache and re-fetches', () async {
      var requestCount = 0;
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          requestCount++;
          return _pageResponse([requestCount], hasMore: false);
        }),
      );

      await repository.fetchAllProducts();
      final refreshed = await repository.fetchAllProducts(forceRefresh: true);

      expect(requestCount, 2);
      expect(refreshed.products.single.id, 2);
    });

    test('invalidateCache forces the next call to re-fetch even without '
        'forceRefresh', () async {
      var requestCount = 0;
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          requestCount++;
          return _pageResponse([1], hasMore: false);
        }),
      );

      await repository.fetchAllProducts();
      VendorProductsRepositoryImpl.invalidateCache();
      await repository.fetchAllProducts();

      expect(requestCount, 2);
    });

    test('evicts the cached catalogue after the TTL elapses', () async {
      VendorProductsRepositoryImpl.debugSetCacheTtl(
        const Duration(milliseconds: 20),
      );

      var requestCount = 0;
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          requestCount++;
          return _pageResponse([requestCount], hasMore: false);
        }),
      );

      await repository.fetchAllProducts();
      await Future<void>.delayed(const Duration(milliseconds: 40));
      final refreshed = await repository.fetchAllProducts();

      expect(requestCount, 2);
      expect(refreshed.products.single.id, 2);
    });
  });

  group('VendorProductsRepositoryImpl.setAvailability', () {
    test('PATCHes the status endpoint with the mapped status and lock_version, '
        'returning the refreshed product', () async {
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          expect(request.method, 'PATCH');
          expect(request.url.path, '/api/v1/vendor/products/my-slug/status');
          expect(request.headers['Authorization'], 'Bearer vendor-token');

          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['lock_version'], 3);
          expect(body['status'], 'published');

          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'product': {
                  'id': 1,
                  'slug': 'my-slug',
                  'lock_version': 4,
                  'name': {'en': 'My Product'},
                  'status': 'published',
                  'stock': 5,
                  'in_stock': true,
                },
              },
            }),
            200,
          );
        }),
      );

      final updated = await repository.setAvailability(
        slug: 'my-slug',
        lockVersion: 3,
        isAvailable: true,
      );

      expect(updated.status, 'published');
      expect(updated.lockVersion, 4);
    });

    test('maps isAvailable: false to a draft status', () async {
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['status'], 'draft');

          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'product': {
                  'id': 1,
                  'slug': 'my-slug',
                  'lock_version': 2,
                  'name': {'en': 'My Product'},
                  'status': 'draft',
                  'stock': 5,
                  'in_stock': true,
                },
              },
            }),
            200,
          );
        }),
      );

      await repository.setAvailability(
        slug: 'my-slug',
        lockVersion: 1,
        isAvailable: false,
      );
    });

    test('throws a conflict exception on a stale lock_version (409)', () async {
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'message':
                  'This product was modified by another request. Refresh the page and retry your changes.',
            }),
            409,
          );
        }),
      );

      try {
        await repository.setAvailability(
          slug: 'my-slug',
          lockVersion: 0,
          isAvailable: true,
        );
        fail('expected a VendorProductsException');
      } on VendorProductsException catch (error) {
        expect(error.isConflict, isTrue);
      }
    });

    test('throws and signals session expiry on a 401 response', () async {
      final initialTicks = SessionExpiryBus.ticks.value;
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'expired-token'),
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({'message': 'Unauthenticated.'}),
            401,
          );
        }),
      );

      await expectLater(
        repository.setAvailability(
          slug: 'my-slug',
          lockVersion: 0,
          isAvailable: true,
        ),
        throwsA(isA<VendorProductsException>()),
      );
      expect(SessionExpiryBus.ticks.value, initialTicks + 1);
    });

    test(
      'throws without calling the backend when there is no stored token',
      () async {
        final repository = VendorProductsRepositoryImpl(
          localStorage: _StubSessionStore(token: null),
          client: MockClient((request) async {
            fail('should not reach the network without a token');
          }),
        );

        await expectLater(
          repository.setAvailability(
            slug: 'my-slug',
            lockVersion: 0,
            isAvailable: true,
          ),
          throwsA(isA<VendorProductsException>()),
        );
      },
    );

    test('updates the matching product in an already-cached catalogue, so a '
        'subsequent cached fetchAllProducts reflects the change', () async {
      final repository = VendorProductsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          if (request.method == 'GET') {
            return _pageResponse([1], hasMore: false);
          }

          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'product': {
                  'id': 1,
                  'slug': 'product-1',
                  'lock_version': 2,
                  'name': {'en': 'Product 1'},
                  'status': 'draft',
                  'stock': 5,
                  'in_stock': false,
                },
              },
            }),
            200,
          );
        }),
      );

      final initial = await repository.fetchAllProducts();
      expect(initial.products.single.status, 'published');

      await repository.setAvailability(
        slug: 'product-1',
        lockVersion: 1,
        isAvailable: false,
      );

      // Served from cache (no further GET), but reflecting the write.
      final afterUpdate = await repository.fetchAllProducts();
      expect(afterUpdate.products.single.status, 'draft');
    });
  });
}
