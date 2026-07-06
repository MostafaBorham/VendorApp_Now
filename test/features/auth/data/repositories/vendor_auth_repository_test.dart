import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/contracts/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';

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
}

void main() {
  group('VendorAuthRepository', () {
    test(
      'login stores the vendor dashboard session from the response cookie',
      () async {
        final store = InMemoryVendorSessionStore();
        final repository = VendorAuthRepository(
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

    test(
      'restoreSession clears the local session when the backend returns 401',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepository(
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
        final repository = VendorAuthRepository(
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
      'logout clears the local session even when the revoke request fails',
      () async {
        final store = InMemoryVendorSessionStore()
          ..token = 'dashboard-token'
          ..actorType = 'vendor';
        final repository = VendorAuthRepository(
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

    test(
      'changePassword maps validation 422 responses to validation errors',
      () async {
        final store = InMemoryVendorSessionStore();
        final repository = VendorAuthRepository(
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
            code: '12345',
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
        final repository = VendorAuthRepository(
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
            code: '99999',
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
  });
}
