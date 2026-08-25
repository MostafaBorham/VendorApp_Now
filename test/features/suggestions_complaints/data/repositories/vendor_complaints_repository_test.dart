import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/contracts/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/data/repositories/vendor_complaints_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/exceptions/vendor_complaints_exception.dart';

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

Map<String, dynamic> _complaintJson(String reference) => {
  'id': 1,
  'reference': reference,
  'type': 'suggestion',
  'message': 'Body',
  'status': 'new',
};

http.Response _pageResponse(List<String> references, {required bool hasMore}) {
  return http.Response(
    jsonEncode({
      'success': true,
      'data': {
        'complaints': references.map(_complaintJson).toList(),
        'pagination': {'has_more': hasMore},
      },
    }),
    200,
  );
}

void main() {
  group('VendorComplaintsRepositoryImpl.submit', () {
    test('POSTs the trimmed payload with the stored bearer token', () async {
      final repository = VendorComplaintsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/vendor/complaints');
          expect(request.headers['Authorization'], 'Bearer vendor-token');

          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['name'], 'Vendor Owner');
          expect(body['type'], 'complaint');

          return http.Response(jsonEncode({'success': true}), 201);
        }),
      );

      await repository.submit(
        name: ' Vendor Owner ',
        phone: '0500000000',
        email: 'owner@example.test',
        type: 'complaint',
        message: 'Body',
      );
    });

    test(
      'throws without calling the backend when there is no stored token',
      () async {
        var wasCalled = false;
        final repository = VendorComplaintsRepositoryImpl(
          localStorage: _StubSessionStore(token: null),
          client: MockClient((request) async {
            wasCalled = true;
            return http.Response('{}', 200);
          }),
        );

        await expectLater(
          repository.submit(
            name: 'a',
            phone: 'b',
            email: 'c',
            type: 'suggestion',
            message: 'd',
          ),
          throwsA(isA<VendorComplaintsException>()),
        );
        expect(wasCalled, isFalse);
      },
    );

    test('throws and signals session expiry on a 401 response', () async {
      final initialTicks = SessionExpiryBus.ticks.value;

      final repository = VendorComplaintsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient((request) async => http.Response('{}', 401)),
      );

      await expectLater(
        repository.submit(
          name: 'a',
          phone: 'b',
          email: 'c',
          type: 'suggestion',
          message: 'd',
        ),
        throwsA(isA<VendorComplaintsException>()),
      );
      expect(SessionExpiryBus.ticks.value, initialTicks + 1);
    });

    test(
      'surfaces the backend\'s first validation error message on a 422',
      () async {
        final repository = VendorComplaintsRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({
                'success': false,
                'message': 'Validation failed.',
                'errors': {
                  'email': ['The email field must be a valid email address.'],
                },
              }),
              422,
            );
          }),
        );

        await expectLater(
          repository.submit(
            name: 'a',
            phone: 'b',
            email: 'c',
            type: 'suggestion',
            message: 'd',
          ),
          throwsA(
            isA<VendorComplaintsException>()
                .having(
                  (e) => e.message,
                  'message',
                  'The email field must be a valid email address.',
                )
                .having(
                  (e) => e.isValidationFailure,
                  'isValidationFailure',
                  true,
                ),
          ),
        );
      },
    );

    test('a transport failure classifies as a network failure', () async {
      final repository = VendorComplaintsRepositoryImpl(
        localStorage: _StubSessionStore(token: 'vendor-token'),
        client: MockClient(
          (request) async => throw http.ClientException('offline'),
        ),
      );

      await expectLater(
        repository.submit(
          name: 'a',
          phone: 'b',
          email: 'c',
          type: 'suggestion',
          message: 'd',
        ),
        throwsA(
          isA<VendorComplaintsException>().having(
            (e) => e.isNetworkFailure,
            'isNetworkFailure',
            true,
          ),
        ),
      );
    });
  });

  group('VendorComplaintsRepositoryImpl.fetchMySubmissionsPage', () {
    test(
      'requests the given page and reports hasMore from the pagination block',
      () async {
        final repository = VendorComplaintsRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient((request) async {
            expect(request.method, 'GET');
            expect(request.url.queryParameters['page'], '2');
            return _pageResponse(['CMP-00002'], hasMore: true);
          }),
        );

        final result = await repository.fetchMySubmissionsPage(page: 2);

        expect(result.submissions, hasLength(1));
        expect(result.submissions.single.reference, 'CMP-00002');
        expect(result.hasMore, isTrue);
      },
    );

    test(
      'hasMore is false once the backend reports no further pages',
      () async {
        final repository = VendorComplaintsRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient(
            (request) async => _pageResponse([], hasMore: false),
          ),
        );

        final result = await repository.fetchMySubmissionsPage(page: 1);

        expect(result.submissions, isEmpty);
        expect(result.hasMore, isFalse);
      },
    );

    test(
      'throws without calling the backend when there is no stored token',
      () async {
        var wasCalled = false;
        final repository = VendorComplaintsRepositoryImpl(
          localStorage: _StubSessionStore(token: null),
          client: MockClient((request) async {
            wasCalled = true;
            return http.Response('{}', 200);
          }),
        );

        await expectLater(
          repository.fetchMySubmissionsPage(page: 1),
          throwsA(isA<VendorComplaintsException>()),
        );
        expect(wasCalled, isFalse);
      },
    );

    test(
      'throws a server-classified exception when a 200 response has an invalid complaints list shape',
      () async {
        final repository = VendorComplaintsRepositoryImpl(
          localStorage: _StubSessionStore(token: 'vendor-token'),
          client: MockClient(
            (request) async => http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'complaints': {'unexpected': true},
                  'pagination': {'has_more': false},
                },
              }),
              200,
            ),
          ),
        );

        await expectLater(
          repository.fetchMySubmissionsPage(page: 1),
          throwsA(
            isA<VendorComplaintsException>()
                .having(
                  (e) => e.message,
                  'message',
                  'Invalid complaints response.',
                )
                .having(
                  (e) => e.kind,
                  'kind',
                  VendorComplaintsFailureKind.server,
                ),
          ),
        );
      },
    );
  });
}
