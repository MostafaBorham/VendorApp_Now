import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/contracts/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/products/data/repositories/vendor_products_repository_impl.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
}

class InMemoryVendorSessionStore implements VendorSessionStore {
  String? token;
  String? actorType;

  @override
  Future<void> deleteDashboardSession() async {
    token = null;
    actorType = null;
  }

  @override
  Future<String?> getClientToken() async => token;

  @override
  Future<String?> getDashboardActorType() async => actorType;

  @override
  Future<void> storeDashboardSession({
    required String token,
    required String actorType,
  }) async {
    this.token = token;
    this.actorType = actorType;
  }

  @override
  Future<void> storeFcmDeviceToken(String token) async {}

  @override
  Future<String?> storedFcmDeviceTokenOrNull() async => null;

  @override
  Future<void> clearFcmDeviceToken() async {}
}

void main() {
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  setUp(VendorProductsRepositoryImpl.invalidateCache);

  group('VendorAuthRepositoryImpl', () {
    test(
      'login stores the vendor dashboard session from the response cookie',
      () async {
        final store = InMemoryVendorSessionStore();
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            expect(request.url.path, '/api/v1/auth/vendor/login');

            return http.Response(
              jsonEncode({
                'data': {
                  'vendor': {
                    'id': 12,
                    'email': 'owner@vendor.test',
                    'must_change_password': false,
                  },
                },
              }),
              200,
              headers: {
                'set-cookie':
                    'vendor_dashboard_token=dashboard-token; Path=/; HttpOnly',
              },
            );
          }),
        );

        final session = await repository.login(
          email: 'owner@vendor.test',
          password: 'VendorPass123',
        );

        expect(session.token, 'dashboard-token');
        expect(session.vendorId, 12);
        expect(store.token, 'dashboard-token');
        expect(store.actorType, 'vendor');
      },
    );

    test('login stores the vendor dashboard session from the response body '
        'token when remember is false and no cookie is set', () async {
      final store = InMemoryVendorSessionStore();
      final repository = VendorAuthRepositoryImpl(
        localStorage: store,
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/auth/vendor/login');

          return http.Response(
            jsonEncode({
              'data': {
                'vendor': {
                  'id': 12,
                  'email': 'owner@vendor.test',
                  'must_change_password': false,
                },
                'token': 'body-token',
              },
            }),
            200,
          );
        }),
      );

      final session = await repository.login(
        email: 'owner@vendor.test',
        password: 'VendorPass123',
      );

      expect(session.token, 'body-token');
      expect(session.vendorId, 12);
      expect(store.token, 'body-token');
      expect(store.actorType, 'vendor');
    });

    test(
      'login throws a server error when the body token is not a string',
      () async {
        final store = InMemoryVendorSessionStore();
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            expect(request.url.path, '/api/v1/auth/vendor/login');

            return http.Response(
              jsonEncode({
                'data': {
                  'vendor': {
                    'id': 12,
                    'email': 'owner@vendor.test',
                    'must_change_password': false,
                  },
                  'token': {'value': 'body-token'},
                },
              }),
              200,
            );
          }),
        );

        await expectLater(
          repository.login(
            email: 'owner@vendor.test',
            password: 'VendorPass123',
          ),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.serverCode,
            ),
          ),
        );
      },
    );

    test(
      'restoreSession clears the local session when the backend returns 401',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            expect(request.url.path, '/api/v1/vendor/profile');
            return http.Response(
              jsonEncode({'message': 'Unauthenticated.'}),
              401,
            );
          }),
        );

        final session = await repository.restoreSession();

        expect(session, isNull);
        expect(store.token, isNull);
        expect(store.actorType, isNull);
      },
    );

    test(
      'restoreSession clears the local session when the backend returns 423 suspended',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            expect(request.url.path, '/api/v1/vendor/profile');
            return http.Response(
              jsonEncode({
                'message': 'This vendor account has been suspended.',
              }),
              423,
            );
          }),
        );

        await expectLater(
          repository.restoreSession(),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.suspendedCode,
            ),
          ),
        );

        expect(store.token, isNull);
        expect(store.actorType, isNull);
      },
    );

    test(
      'restoreSession maps a backend 404 to a server error, not a network error',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            expect(request.url.path, '/api/v1/vendor/profile');
            return http.Response(
              jsonEncode({'message': 'Route not found.'}),
              404,
            );
          }),
        );

        await expectLater(
          repository.restoreSession(),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.serverCode,
            ),
          ),
        );
      },
    );

    test(
      'restoreSession retries transient profile GET transport failures before succeeding',
      () async {
        var attempts = 0;
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            expect(request.url.path, '/api/v1/vendor/profile');
            attempts++;
            if (attempts < 3) {
              throw http.ClientException('temporary offline');
            }
            return http.Response(
              jsonEncode({
                'data': {
                  'vendor': {
                    'id': 12,
                    'email': 'owner@vendor.test',
                    'must_change_password': false,
                  },
                },
              }),
              200,
            );
          }),
        );

        final session = await repository.restoreSession();

        expect(attempts, 3);
        expect(session, isNotNull);
        expect(session!.vendorId, 12);
      },
    );

    test(
      'restoreSession rejects a 200 profile payload that does not contain data.vendor',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            expect(request.url.path, '/api/v1/vendor/profile');
            return http.Response(
              jsonEncode({
                'data': {
                  'profile': {'id': 12},
                },
              }),
              200,
            );
          }),
        );

        await expectLater(
          repository.restoreSession(),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.serverCode,
            ),
          ),
        );
      },
    );

    test(
      'logout clears the local session even when the revoke request fails',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            throw http.ClientException('offline');
          }),
        );

        await repository.logout();

        expect(store.token, isNull);
        expect(store.actorType, isNull);
      },
    );

    test('logout drops the cached product catalogue, so a different vendor '
        'signing in on the same device never sees it', () async {
      final store = InMemoryVendorSessionStore()
        ..token = 'dashboard-token'
        ..actorType = 'vendor';
      final repository = VendorAuthRepositoryImpl(
        localStorage: store,
        client: MockClient((request) async {
          throw http.ClientException('offline');
        }),
      );

      var productsRequestCount = 0;
      final productsRepository = VendorProductsRepositoryImpl(
        localStorage: store,
        client: MockClient((request) async {
          productsRequestCount++;
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'products': [
                  {
                    'id': 1,
                    'slug': 'p1',
                    'name': {'en': 'Cached Product'},
                    'in_stock': true,
                  },
                ],
                'pagination': {'has_more': false},
              },
            }),
            200,
          );
        }),
      );

      await productsRepository.fetchAllProducts();
      expect(productsRequestCount, 1);

      // Still fresh — served from cache, no second request.
      await productsRepository.fetchAllProducts();
      expect(productsRequestCount, 1);

      await repository.logout();

      // A different vendor signs in on the same device/app session.
      store.token = 'a-different-vendors-token';

      // The cache is gone: fetching again has to hit the network rather
      // than serving the first vendor's cached products.
      await productsRepository.fetchAllProducts();
      expect(productsRequestCount, 2);
    });

    test(
      'changePassword maps validation 422 responses to validation errors',
      () async {
        final store = InMemoryVendorSessionStore();
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({
                'message': 'The password field format is invalid.',
                'errors': {
                  'password': ['The password field format is invalid.'],
                },
              }),
              422,
            );
          }),
        );

        expect(
          () => repository.changePassword(
            password: 'weakpass',
            email: 'owner@vendor.test',
            resetToken: 'reset-token',
          ),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.validationCode,
            ),
          ),
        );
      },
    );

    test(
      'changePassword preserves invalid OTP responses separately from validation errors',
      () async {
        final store = InMemoryVendorSessionStore();
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({'message': 'The provided OTP code is invalid.'}),
              422,
            );
          }),
        );

        expect(
          () => repository.changePassword(
            password: 'VendorPass123',
            email: 'owner@vendor.test',
            resetToken: 'reset-token',
          ),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.invalidOtpCode,
            ),
          ),
        );
      },
    );

    test('changePassword (authenticated flow) stores the fresh token issued by '
        'the backend instead of reusing the now-revoked one', () async {
      final store = InMemoryVendorSessionStore()
        ..token = 'old-revoked-token'
        ..actorType = 'vendor';
      final repository = VendorAuthRepositoryImpl(
        localStorage: store,
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/auth/vendor/password/change');
          expect(request.headers['Authorization'], 'Bearer old-revoked-token');

          return http.Response(
            jsonEncode({
              'data': {
                'vendor': {
                  'id': 12,
                  'email': 'owner@vendor.test',
                  'must_change_password': false,
                },
              },
            }),
            200,
            headers: {
              'set-cookie':
                  'vendor_dashboard_token=fresh-token; Path=/; HttpOnly',
            },
          );
        }),
      );

      await repository.changePassword(password: 'NewVendorPass123');

      expect(store.token, 'fresh-token');
      expect(store.actorType, 'vendor');
    });

    test(
      'verifyPasswordResetOtp posts the code and returns the reset token',
      () async {
        late String requestBody;
        final repository = VendorAuthRepositoryImpl(
          localStorage: InMemoryVendorSessionStore(),
          client: MockClient((request) async {
            expect(
              request.url.path,
              '/api/v1/auth/vendor/password/reset/verify-otp',
            );
            requestBody = request.body;

            return http.Response(
              jsonEncode({
                'data': {'reset_token': 'the-reset-token'},
              }),
              200,
            );
          }),
        );

        final token = await repository.verifyPasswordResetOtp(
          email: 'owner@vendor.test',
          code: '12345',
        );

        expect(token, 'the-reset-token');
        expect(requestBody, contains('12345'));
        expect(requestBody, contains('owner@vendor.test'));
      },
    );

    test(
      'verifyPasswordResetOtp maps an invalid code (422) to an auth exception',
      () async {
        final repository = VendorAuthRepositoryImpl(
          localStorage: InMemoryVendorSessionStore(),
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({'message': 'The provided OTP code is invalid.'}),
              422,
            );
          }),
        );

        expect(
          () => repository.verifyPasswordResetOtp(
            email: 'owner@vendor.test',
            code: '00000',
          ),
          throwsA(isA<VendorAuthException>()),
        );
      },
    );

    test(
      'verifyPasswordResetOtp throws a server error when no token is returned',
      () async {
        final repository = VendorAuthRepositoryImpl(
          localStorage: InMemoryVendorSessionStore(),
          client: MockClient((request) async {
            return http.Response(jsonEncode({'data': {}}), 200);
          }),
        );

        expect(
          () => repository.verifyPasswordResetOtp(
            email: 'owner@vendor.test',
            code: '12345',
          ),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.serverCode,
            ),
          ),
        );
      },
    );

    test(
      'changePassword (reset flow) sends reset_token — never the raw code',
      () async {
        late String requestBody;
        late String requestPath;
        final repository = VendorAuthRepositoryImpl(
          localStorage: InMemoryVendorSessionStore(),
          client: MockClient((request) async {
            requestPath = request.url.path;
            requestBody = request.body;
            return http.Response(jsonEncode({'success': true}), 200);
          }),
        );

        await repository.changePassword(
          password: 'NewVendorPass123',
          email: 'owner@vendor.test',
          resetToken: 'the-reset-token',
        );

        expect(requestPath, '/api/v1/auth/vendor/password/reset');
        expect(requestBody, contains('reset_token'));
        expect(requestBody, contains('the-reset-token'));
        expect(requestBody, isNot(contains('"code"')));
      },
    );

    test(
      'requestPasswordResetOtp rejects an empty 200 body as a malformed success response',
      () async {
        final repository = VendorAuthRepositoryImpl(
          localStorage: InMemoryVendorSessionStore(),
          client: MockClient((request) async {
            expect(
              request.url.path,
              '/api/v1/auth/vendor/password/reset/request-otp',
            );
            return http.Response('', 200);
          }),
        );

        await expectLater(
          repository.requestPasswordResetOtp(email: 'owner@vendor.test'),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.serverCode,
            ),
          ),
        );
      },
    );

    test(
      'updateStoreStatus PUTs is_open to the store-status endpoint',
      () async {
        late String requestPath;
        late String requestMethod;
        late String requestBody;
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            requestPath = request.url.path;
            requestMethod = request.method;
            requestBody = request.body;
            return http.Response('', 200);
          }),
        );

        await repository.updateStoreStatus(true);

        expect(requestPath, '/api/v1/vendor/store-status');
        expect(requestMethod, 'PUT');
        expect(requestBody, contains('"is_open":true'));
      },
    );

    test(
      'updateStoreStatus signals session expiry and throws on a 401 response',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({'message': 'Unauthenticated.'}),
              401,
            );
          }),
        );

        await expectLater(
          repository.updateStoreStatus(true),
          throwsA(isA<VendorAuthException>()),
        );
      },
    );

    test(
      'updateStoreStatus keeps unrelated statuses like 409 as a generic server error',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            // 409 is one of the codes VendorAuthErrorMapper maps to
            // must-change-password for the login flow — meaningless for a
            // store-status conflict.
            return http.Response(
              jsonEncode({'message': 'Store cannot be opened right now.'}),
              409,
            );
          }),
        );

        await expectLater(
          repository.updateStoreStatus(true),
          throwsA(
            isA<VendorAuthException>()
                .having(
                  (error) => error.code,
                  'code',
                  VendorAuthException.serverCode,
                )
                .having(
                  (error) => error.message,
                  'message',
                  'Store cannot be opened right now.',
                ),
          ),
        );
      },
    );

    test(
      'updateStoreStatus maps a 422 response to a validation error',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({'message': 'Store status is invalid.'}),
              422,
            );
          }),
        );

        await expectLater(
          repository.updateStoreStatus(true),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.validationCode,
            ),
          ),
        );
      },
    );

    test(
      'updateStoreStatus maps a 423 response to a suspended error',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({'message': 'Vendor account is suspended.'}),
              423,
            );
          }),
        );

        await expectLater(
          repository.updateStoreStatus(true),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.suspendedCode,
            ),
          ),
        );
      },
    );

    test(
      'updateStoreStatus maps a 429 response to a rate-limited error',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({'message': 'Too many attempts.'}),
              429,
            );
          }),
        );

        await expectLater(
          repository.updateStoreStatus(true),
          throwsA(
            isA<VendorAuthException>().having(
              (error) => error.code,
              'code',
              VendorAuthException.rateLimitedCode,
            ),
          ),
        );
      },
    );

    test(
      'updateStoreStatus ignores a non-string backend message instead of throwing a TypeError',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({
                'message': {'text': 'Store cannot be opened right now.'},
              }),
              500,
            );
          }),
        );

        await expectLater(
          repository.updateStoreStatus(true),
          throwsA(
            isA<VendorAuthException>()
                .having(
                  (error) => error.code,
                  'code',
                  VendorAuthException.serverCode,
                )
                .having((error) => error.message, 'message', isNull),
          ),
        );
      },
    );

    test('fetchProfileDetails parses phone and the already-locale-resolved '
        'city.name, and sends the requested lang header', () async {
      late Map<String, String> requestHeaders;
      final store = InMemoryVendorSessionStore()
        ..token = 'dashboard-token'
        ..actorType = 'vendor';
      final repository = VendorAuthRepositoryImpl(
        localStorage: store,
        client: MockClient((request) async {
          expect(request.url.path, '/api/v1/vendor/profile');
          requestHeaders = request.headers;

          return http.Response(
            jsonEncode({
              'data': {
                'vendor': {
                  'id': 12,
                  'email': 'owner@vendor.test',
                  'must_change_password': false,
                  'phone': '0570747516',
                  'city': {
                    'id': 3,
                    'name': 'الرياض',
                    'name_ar': 'الرياض',
                    'name_en': 'Riyadh',
                  },
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final session = await repository.fetchProfileDetails(lang: 'ar');

      expect(session.phone, '0570747516');
      expect(session.cityName, 'الرياض');
      expect(requestHeaders['lang'], 'ar');
    });

    test('fetchProfileDetails throws without hitting the network when no '
        'session token is stored', () async {
      final repository = VendorAuthRepositoryImpl(
        localStorage: InMemoryVendorSessionStore(),
        client: MockClient((request) async {
          fail('should not have made a request without a stored token');
        }),
      );

      await expectLater(
        repository.fetchProfileDetails(),
        throwsA(isA<VendorAuthException>()),
      );
    });

    test('updateProfile sends name translations under ar/en keys', () async {
      late String requestMethod;
      late String requestPath;
      late String requestBody;
      final store = InMemoryVendorSessionStore()
        ..token = 'dashboard-token'
        ..actorType = 'vendor';
      final repository = VendorAuthRepositoryImpl(
        localStorage: store,
        client: MockClient((request) async {
          requestMethod = request.method;
          requestPath = request.url.path;
          requestBody = request.body;

          return http.Response(
            jsonEncode({
              'data': {
                'vendor': {
                  'id': 12,
                  'email': 'owner@vendor.test',
                  'must_change_password': false,
                  'name': 'اسم جديد',
                  'phone': '0512345678',
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final session = await repository.updateProfile(
        nameTranslations: {'en': 'New name', 'ar': 'اسم جديد'},
        phone: '0512345678',
        lang: 'ar',
      );

      expect(requestMethod, 'PUT');
      expect(requestPath, '/api/v1/vendor/profile');
      expect(
        requestBody,
        '{"name":{"en":"New name","ar":"اسم جديد"},"phone":"0512345678"}',
      );
      expect(session.storeNameTranslations, {'en': 'اسم جديد'});
      expect(session.phone, '0512345678');
    });

    test('updateProfile surfaces the backend\'s own validation message on a '
        '422 (e.g. a phone number already taken by another vendor)', () async {
      final store = InMemoryVendorSessionStore()
        ..token = 'dashboard-token'
        ..actorType = 'vendor';
      final repository = VendorAuthRepositoryImpl(
        localStorage: store,
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'message': 'The given data was invalid.',
              'errors': {
                'phone': ['The phone has already been taken.'],
              },
            }),
            422,
          );
        }),
      );

      await expectLater(
        repository.updateProfile(
          nameTranslations: {'ar': 'اسم'},
          phone: '0512345678',
        ),
        throwsA(
          isA<VendorAuthException>().having(
            (error) => error.code,
            'code',
            VendorAuthException.validationCode,
          ),
        ),
      );
    });

    test(
      'updateProfile signals session expiry and throws on a 401 response',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({'message': 'Unauthenticated.'}),
              401,
            );
          }),
        );

        await expectLater(
          repository.updateProfile(nameTranslations: {'ar': 'اسم'}),
          throwsA(isA<VendorAuthException>()),
        );
      },
    );

    test('uploadLogo posts the file under the "image" multipart field name and '
        'returns the refreshed session', () async {
      late String requestMethod;
      late String requestPath;
      late String contentType;
      final store = InMemoryVendorSessionStore()
        ..token = 'dashboard-token'
        ..actorType = 'vendor';
      final repository = VendorAuthRepositoryImpl(
        localStorage: store,
        client: MockClient.streaming((request, bodyStream) async {
          requestMethod = request.method;
          requestPath = request.url.path;
          contentType = request.headers['content-type'] ?? '';
          // Drain the multipart body stream so the request completes.
          await bodyStream.drain<void>();

          return http.StreamedResponse(
            Stream.value(
              utf8.encode(
                jsonEncode({
                  'data': {
                    'vendor': {
                      'id': 12,
                      'email': 'owner@vendor.test',
                      'must_change_password': false,
                      'profile_img_url': {
                        'download_url': 'https://cdn.test/logo.png',
                      },
                    },
                  },
                }),
              ),
            ),
            200,
          );
        }),
      );

      final tempFile = await File(
        '${Directory.systemTemp.path}/vendor_logo_test.png',
      ).writeAsBytes([0, 1, 2, 3]);
      addTearDown(() async {
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      });

      final session = await repository.uploadLogo(
        imagePath: tempFile.path,
        lang: 'en',
      );

      expect(requestMethod, 'POST');
      expect(requestPath, '/api/v1/vendor/profile/logo');
      expect(contentType, contains('multipart/form-data'));
      expect(session.logoUrl, 'https://cdn.test/logo.png');
    });

    test(
      'uploadLogo allows slow multipart responses that exceed the default request timeout',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepositoryImpl(
          localStorage: store,
          client: MockClient.streaming((request, bodyStream) async {
            expect(request.url.path, '/api/v1/vendor/profile/logo');
            await bodyStream.drain<void>();
            await Future<void>.delayed(const Duration(seconds: 16));

            return http.StreamedResponse(
              Stream.value(
                utf8.encode(
                  jsonEncode({
                    'data': {
                      'vendor': {
                        'id': 12,
                        'email': 'owner@vendor.test',
                        'must_change_password': false,
                        'profile_img_url': {
                          'download_url': 'https://cdn.test/slow-logo.png',
                        },
                      },
                    },
                  }),
                ),
              ),
              200,
            );
          }),
        );

        final tempFile = await File(
          '${Directory.systemTemp.path}/vendor_logo_slow_test.png',
        ).writeAsBytes([0, 1, 2, 3]);
        addTearDown(() async {
          if (await tempFile.exists()) {
            await tempFile.delete();
          }
        });

        final session = await repository.uploadLogo(
          imagePath: tempFile.path,
          lang: 'en',
        );

        expect(session.logoUrl, 'https://cdn.test/slow-logo.png');
      },
      timeout: const Timeout(Duration(seconds: 25)),
    );

    test('login forwards the remember flag to the backend', () async {
      late String requestBody;
      final repository = VendorAuthRepositoryImpl(
        localStorage: InMemoryVendorSessionStore(),
        client: MockClient((request) async {
          requestBody = request.body;
          return http.Response(
            jsonEncode({
              'data': {
                'vendor': {
                  'id': 1,
                  'email': 'owner@vendor.test',
                  'must_change_password': false,
                },
              },
            }),
            200,
            headers: {
              'set-cookie': 'vendor_dashboard_token=tok; Path=/; HttpOnly',
            },
          );
        }),
      );

      await repository.login(
        email: 'owner@vendor.test',
        password: 'password',
        remember: true,
      );

      expect(requestBody, contains('"remember":true'));
    });
  });
}
