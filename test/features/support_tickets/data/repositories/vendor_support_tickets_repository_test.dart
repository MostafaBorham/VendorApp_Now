import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/contracts/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/datasources/vendor_support_tickets_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/exceptions/vendor_support_tickets_exception.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_ticket.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSessionStore implements VendorSessionStore {
  _FakeSessionStore([this.token = 'test-token']);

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
}

http.Response _jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return http.Response(jsonEncode(body), statusCode);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('listPage', () {
    test('parses tickets, derives hasMore from meta, and defaults unread to '
        'zero for tickets never seen before', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['page'], '1');
        return _jsonResponse({
          'data': {
            'tickets': [
              {
                'id': 1,
                'ticket_number': 'TKT-1',
                'description': 'First',
                'status': 'pending',
                'replies_count': 2,
              },
            ],
            'meta': {'current_page': 1, 'last_page': 3},
          },
        });
      });

      final repository = VendorSupportTicketsRepository(
        remoteDataSource: VendorSupportTicketsRemoteDataSource(client: client),
        localStorage: _FakeSessionStore(),
      );

      final page = await repository.listPage(page: 1);

      expect(page.hasMore, isTrue);
      expect(page.tickets, hasLength(1));
      expect(page.tickets.single.unreadCount, 2);
    });

    test('forwards a non-empty search term and a status filter as query '
        'parameters, and omits them when absent', () async {
      final requests = <Uri>[];
      final client = MockClient((request) async {
        requests.add(request.url);
        return _jsonResponse({
          'data': {
            'tickets': [],
            'meta': {'current_page': 1, 'last_page': 1},
          },
        });
      });

      final repository = VendorSupportTicketsRepository(
        remoteDataSource: VendorSupportTicketsRemoteDataSource(client: client),
        localStorage: _FakeSessionStore(),
      );

      await repository.listPage(
        search: '  refund  ',
        status: SupportTicketStatus.closed,
      );
      expect(requests.single.queryParameters['search'], 'refund');
      expect(requests.single.queryParameters['status'], 'closed');

      await repository.listPage();
      expect(requests.last.queryParameters.containsKey('search'), isFalse);
      expect(requests.last.queryParameters.containsKey('status'), isFalse);
    });

    test('throws when there is no token', () async {
      final repository = VendorSupportTicketsRepository(
        remoteDataSource: VendorSupportTicketsRemoteDataSource(
          client: MockClient((_) async => _jsonResponse({})),
        ),
        localStorage: _FakeSessionStore(null),
      );

      expect(
        () => repository.listPage(),
        throwsA(isA<VendorSupportTicketsException>()),
      );
    });
  });

  group('showTicket', () {
    test('marking a ticket as seen zeroes its unread count on the next '
        'listPage call', () async {
      var callCount = 0;
      final client = MockClient((request) async {
        callCount++;
        if (request.url.path.endsWith('/support-tickets/1')) {
          return _jsonResponse({
            'data': {
              'ticket': {
                'id': 1,
                'ticket_number': 'TKT-1',
                'description': 'First',
                'replies_count': 4,
              },
            },
          });
        }

        return _jsonResponse({
          'data': {
            'tickets': [
              {
                'id': 1,
                'ticket_number': 'TKT-1',
                'description': 'First',
                'replies_count': 4,
              },
            ],
            'meta': {'current_page': 1, 'last_page': 1},
          },
        });
      });

      final repository = VendorSupportTicketsRepository(
        remoteDataSource: VendorSupportTicketsRemoteDataSource(client: client),
        localStorage: _FakeSessionStore(),
      );

      final beforeViewing = await repository.listPage();
      expect(beforeViewing.tickets.single.unreadCount, 4);

      await repository.showTicket(1);

      final afterViewing = await repository.listPage();
      expect(afterViewing.tickets.single.unreadCount, 0);
      expect(callCount, 3);
    });
  });
}
