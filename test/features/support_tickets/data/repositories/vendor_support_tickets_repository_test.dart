import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/contracts/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/datasources/vendor_support_tickets_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/exceptions/vendor_support_tickets_exception.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/pending_attachment.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket.dart';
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

  @override
  Future<void> storeFcmDeviceToken(String token) async {}

  @override
  Future<String?> storedFcmDeviceTokenOrNull() async => null;

  @override
  Future<void> clearFcmDeviceToken() async {}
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

      final repository = VendorSupportTicketsRepositoryImpl(
        remoteDataSource: VendorSupportTicketsRemoteDataSource(client: client),
        localStorage: _FakeSessionStore(),
      );

      final page = await repository.listPage(page: 1);

      expect(page.hasMore, isTrue);
      expect(page.tickets, hasLength(1));
      expect(page.tickets.single.unreadCount, 2);
      expect(page.stats, isNull);
    });

    test('parses the stats block when present', () async {
      final client = MockClient(
        (request) async => _jsonResponse({
          'data': {
            'tickets': [],
            'meta': {'current_page': 1, 'last_page': 1},
            'stats': {
              'total': 10,
              'pending': 3,
              'processing': 2,
              'under_review': 1,
              'closed': 4,
            },
          },
        }),
      );

      final repository = VendorSupportTicketsRepositoryImpl(
        remoteDataSource: VendorSupportTicketsRemoteDataSource(client: client),
        localStorage: _FakeSessionStore(),
      );

      final page = await repository.listPage();

      expect(page.stats, isNotNull);
      expect(page.stats!.total, 10);
      expect(page.stats!.pending, 3);
      expect(page.stats!.processing, 2);
      expect(page.stats!.underReview, 1);
      expect(page.stats!.closed, 4);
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

      final repository = VendorSupportTicketsRepositoryImpl(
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
      final repository = VendorSupportTicketsRepositoryImpl(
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

    test(
      'throws when a 200 response contains an invalid tickets list shape instead of returning an empty page',
      () async {
        final repository = VendorSupportTicketsRepositoryImpl(
          remoteDataSource: VendorSupportTicketsRemoteDataSource(
            client: MockClient(
              (_) async => _jsonResponse({
                'data': {
                  'tickets': {'unexpected': true},
                  'meta': {'current_page': 1, 'last_page': 1},
                },
              }),
            ),
          ),
          localStorage: _FakeSessionStore(),
        );

        await expectLater(
          repository.listPage(),
          throwsA(
            isA<VendorSupportTicketsException>().having(
              (e) => e.message,
              'message',
              'Invalid support tickets response.',
            ),
          ),
        );
      },
    );

    test(
      'surfaces a non-success response even when the backend message is not a string',
      () async {
        final repository = VendorSupportTicketsRepositoryImpl(
          remoteDataSource: VendorSupportTicketsRemoteDataSource(
            client: MockClient(
              (_) async => _jsonResponse({
                'message': {'text': 'broken'},
              }, statusCode: 500),
            ),
          ),
          localStorage: _FakeSessionStore(),
        );

        await expectLater(
          repository.listPage(),
          throwsA(
            isA<VendorSupportTicketsException>()
                .having((e) => e.statusCode, 'statusCode', 500)
                .having((e) => e.message, 'message', isNull),
          ),
        );
      },
    );
  });

  group('createTicket', () {
    test('base64-encodes every attachment into the inline {file_data, '
        'file_name} shape the backend expects, in order', () async {
      Map<String, dynamic>? capturedBody;
      final client = MockClient((request) async {
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return _jsonResponse({
          'data': {
            'ticket': {'id': 1, 'ticket_number': 'TKT-1', 'description': 'd'},
          },
        }, statusCode: 201);
      });

      final repository = VendorSupportTicketsRepositoryImpl(
        remoteDataSource: VendorSupportTicketsRemoteDataSource(client: client),
        localStorage: _FakeSessionStore(),
      );

      await repository.createTicket(
        title: 'title',
        description: 'description',
        attachments: [
          PendingAttachment(
            bytes: Uint8List.fromList([1, 2, 3]),
            fileName: 'a.jpg',
            mimeType: 'image/jpeg',
          ),
          PendingAttachment(
            bytes: Uint8List.fromList([4, 5, 6]),
            fileName: 'b.png',
            mimeType: 'image/png',
          ),
        ],
      );

      final sentAttachments = capturedBody!['attachments'] as List;
      expect(sentAttachments, hasLength(2));
      expect(sentAttachments[0], {
        'file_data': 'data:image/jpeg;base64,${base64Encode([1, 2, 3])}',
        'file_name': 'a.jpg',
      });
      expect(sentAttachments[1], {
        'file_data': 'data:image/png;base64,${base64Encode([4, 5, 6])}',
        'file_name': 'b.png',
      });
    });

    test('omits the attachments field entirely when there are none', () async {
      Map<String, dynamic>? capturedBody;
      final client = MockClient((request) async {
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return _jsonResponse({
          'data': {
            'ticket': {'id': 1, 'ticket_number': 'TKT-1', 'description': 'd'},
          },
        }, statusCode: 201);
      });

      final repository = VendorSupportTicketsRepositoryImpl(
        remoteDataSource: VendorSupportTicketsRemoteDataSource(client: client),
        localStorage: _FakeSessionStore(),
      );

      await repository.createTicket(title: 'title', description: 'description');

      expect(capturedBody!.containsKey('attachments'), isFalse);
    });

    test(
      'encodes file-backed attachments without requiring in-memory bytes',
      () async {
        Map<String, dynamic>? capturedBody;
        final client = MockClient((request) async {
          capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
          return _jsonResponse({
            'data': {
              'ticket': {'id': 1, 'ticket_number': 'TKT-1', 'description': 'd'},
            },
          }, statusCode: 201);
        });

        final file = File(
          '${Directory.systemTemp.path}/vendor_support_ticket_attachment_test.bin',
        );
        await file.writeAsBytes([7, 8, 9], flush: true);
        addTearDown(() async {
          if (await file.exists()) {
            await file.delete();
          }
        });

        final repository = VendorSupportTicketsRepositoryImpl(
          remoteDataSource: VendorSupportTicketsRemoteDataSource(
            client: client,
          ),
          localStorage: _FakeSessionStore(),
        );

        await repository.createTicket(
          title: 'title',
          description: 'description',
          attachments: [
            PendingAttachment(
              filePath: file.path,
              fileName: 'proof.jpg',
              mimeType: 'image/jpeg',
            ),
          ],
        );

        final sentAttachment = (capturedBody!['attachments'] as List).single;
        expect(sentAttachment, {
          'file_data': 'data:image/jpeg;base64,${base64Encode([7, 8, 9])}',
          'file_name': 'proof.jpg',
        });
      },
    );
  });

  group('downloadAttachmentBytes', () {
    test('rejects a URL whose host does not match the backend, without '
        'ever attaching the bearer token to it', () async {
      var requestWasSent = false;
      final client = MockClient((request) async {
        requestWasSent = true;
        return http.Response.bytes([1, 2, 3], 200);
      });

      final repository = VendorSupportTicketsRepositoryImpl(
        remoteDataSource: VendorSupportTicketsRemoteDataSource(client: client),
        localStorage: _FakeSessionStore(),
      );

      await expectLater(
        () => repository.downloadAttachmentBytes(
          'https://evil.example.com/steal-me.jpg',
        ),
        throwsA(isA<VendorSupportTicketsException>()),
      );
      expect(requestWasSent, isFalse);
    });

    test('allows a URL on the backend\'s own host', () async {
      final client = MockClient(
        (request) async => http.Response.bytes([9, 9, 9], 200),
      );

      final repository = VendorSupportTicketsRepositoryImpl(
        remoteDataSource: VendorSupportTicketsRemoteDataSource(client: client),
        localStorage: _FakeSessionStore(),
      );

      final bytes = await repository.downloadAttachmentBytes(
        'https://www.now-delivery.com/api/v1/vendor/support-tickets/1/attachments/2/download',
      );
      expect(bytes, [9, 9, 9]);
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

      final repository = VendorSupportTicketsRepositoryImpl(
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
