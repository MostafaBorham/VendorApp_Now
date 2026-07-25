import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_tickets_page.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/pages/ticket_chat_screen.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/providers/support_tickets_provider.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/widgets/ticket_chat_provider.dart';

/// Records every `createTicket` call so tests can assert exactly which
/// attachments reached the repository, without touching the real
/// image_picker plugin (untestable in a widget test — pending attachments
/// are seeded directly via [pendingAttachmentsProvider] instead of a real
/// gallery pick).
class _RecordingRepository implements VendorSupportTicketsRepository {
  final List<List<Map<String, String>>> createTicketAttachmentCalls = [];

  @override
  Future<Map<String, dynamic>> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<Map<String, String>> attachments = const [],
  }) async {
    createTicketAttachmentCalls.add(attachments);
    return {
      'id': 42,
      'ticket_number': 'TKT-42',
      'description': description,
      'replies': const [],
    };
  }

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async => const SupportTicketsPage(tickets: [], hasMore: false);

  @override
  Future<Map<String, dynamic>> showTicket(int ticketId) async => {};

  @override
  Future<Map<String, dynamic>> reply({
    required int ticketId,
    required String body,
  }) async => {'id': ticketId, 'description': '', 'replies': const []};

  @override
  Future<List<int>> downloadAttachmentBytes(String url) async => const [];

  @override
  void dispose() {}
}

/// A real (if tiny) 1x1 transparent PNG — [Image.memory] must be able to
/// actually decode it, or Flutter's binding logs an async "invalid image
/// data" error that bleeds into whichever test happens to be running next.
final Uint8List _onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUB'
  'AScY42YAAAAASUVORK5CYII=',
);

PendingAttachment _attachment(String name) {
  return PendingAttachment(
    bytes: _onePixelPng,
    fileName: name,
    mimeType: 'image/jpeg',
  );
}

Widget _buildTestable({
  required _RecordingRepository repository,
  required List<PendingAttachment> initialAttachments,
}) {
  return ProviderScope(
    overrides: [
      vendorSupportTicketsRepositoryProvider.overrideWith((ref) => repository),
      pendingAttachmentsProvider.overrideWith((ref) => initialAttachments),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const TicketChatScreen(),
    ),
  );
}

void main() {
  testWidgets(
    'renders a thumbnail for every pending attachment picked from the '
    'gallery',
    (tester) async {
      final repository = _RecordingRepository();

      await tester.pumpWidget(
        _buildTestable(
          repository: repository,
          initialAttachments: [_attachment('a.jpg'), _attachment('b.jpg')],
        ),
      );
      await tester.pump();

      expect(find.byType(Image), findsNWidgets(2));
    },
  );

  testWidgets('removing one pending attachment leaves the others in place', (
    tester,
  ) async {
    final repository = _RecordingRepository();

    await tester.pumpWidget(
      _buildTestable(
        repository: repository,
        initialAttachments: [
          _attachment('a.jpg'),
          _attachment('b.jpg'),
          _attachment('c.jpg'),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(Image), findsNWidgets(3));

    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pump();

    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets(
    'sending includes every remaining pending attachment, each base64-'
    'encoded with its own file name',
    (tester) async {
      final repository = _RecordingRepository();

      await tester.pumpWidget(
        _buildTestable(
          repository: repository,
          initialAttachments: [_attachment('a.jpg'), _attachment('b.jpg')],
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'Please see attached');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(repository.createTicketAttachmentCalls, hasLength(1));
      final sent = repository.createTicketAttachmentCalls.single;
      expect(sent, hasLength(2));
      expect(sent[0]['file_name'], 'a.jpg');
      expect(sent[0]['file_data'], startsWith('data:image/jpeg;base64,'));
      expect(sent[1]['file_name'], 'b.jpg');

      // The composer clears its pending attachments once the send succeeds.
      expect(find.byType(Image), findsNothing);
    },
  );
}
