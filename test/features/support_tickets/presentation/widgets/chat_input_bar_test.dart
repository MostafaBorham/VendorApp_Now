import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_ticket_category.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_ticket_thread.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_tickets_page.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/providers/support_tickets_provider.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/widgets/chat_input_bar.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/widgets/ticket_chat_provider.dart';

/// Records every `createTicket` call so tests can assert exactly which
/// attachments reached the repository, without touching the real
/// image_picker plugin (untestable in a widget test — pending attachments
/// are seeded directly via [pendingAttachmentsProvider] instead of a real
/// gallery pick). Base64 wire-encoding is the repository's own job now (see
/// `attachment_payload_encoder.dart`), covered separately at that layer —
/// this only needs to confirm the composer hands over the right, ordered,
/// un-truncated list of picked attachments.
class _RecordingRepository implements VendorSupportTicketsRepository {
  final List<List<PendingAttachment>> createTicketAttachmentCalls = [];
  final List<String> createTicketCategoryCalls = [];

  /// When set, `createTicket` waits on this instead of resolving
  /// immediately — lets a test hold a request "in flight" to exercise the
  /// double-submit guard deterministically, rather than racing real gesture
  /// timing.
  Completer<SupportTicketThread>? pendingCreateTicketCompleter;

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
    String? idempotencyKey,
  }) async {
    createTicketAttachmentCalls.add(attachments);
    createTicketCategoryCalls.add(category);
    final completer = pendingCreateTicketCompleter;
    if (completer != null) {
      return completer.future;
    }
    return _thread(id: 42, number: 'TKT-42', description: description);
  }

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async => const SupportTicketsPage(tickets: [], hasMore: false);

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async =>
      _thread(id: ticketId);

  @override
  Future<SupportTicketThread> reply({
    required int ticketId,
    required String body,
  }) async => _thread(id: ticketId);

  @override
  Future<List<int>> downloadAttachmentBytes(String url) async => const [];

  @override
  void dispose() {}
}

SupportTicketThread _thread({
  required int id,
  String number = '',
  String description = '',
}) {
  return SupportTicketThread(
    id: id,
    number: number,
    description: description,
    status: SupportTicketStatus.pending,
    category: SupportTicketCategory.other,
    repliesCount: 0,
  );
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

PendingAttachment _pdfAttachment(String name) {
  return PendingAttachment(
    bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
    fileName: name,
    mimeType: 'application/pdf',
  );
}

/// Builds just [ChatInputBar] (not the full `TicketChatScreen`) — the screen
/// scopes its own fresh, explicit overrides for these same providers (so no
/// composer state can leak between visits), which would otherwise shadow
/// whatever a test injects here. Every provider [ChatInputBar] reads is a
/// plain top-level one, so it needs nothing else from `TicketChatScreen`.
Widget _buildTestable({
  required _RecordingRepository repository,
  required List<PendingAttachment> initialAttachments,
}) {
  return ProviderScope(
    overrides: [
      vendorSupportTicketsRepositoryProvider.overrideWith((ref) => repository),
      pendingAttachmentsProvider.overrideWith((ref) => initialAttachments),
      ticketChatProvider.overrideWith(() => TicketChatNotifier()),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const Scaffold(body: ChatInputBar()),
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
    'sending hands the repository every remaining pending attachment, in '
    'order',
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
      expect(sent[0].fileName, 'a.jpg');
      expect(sent[1].fileName, 'b.jpg');

      // The composer clears its pending attachments once the send succeeds.
      expect(find.byType(Image), findsNothing);
    },
  );

  testWidgets('a second send attempt while one is still in flight is a no-op, '
      'preventing a duplicate ticket', (tester) async {
    final repository = _RecordingRepository()
      ..pendingCreateTicketCompleter = Completer<SupportTicketThread>();

    await tester.pumpWidget(
      _buildTestable(repository: repository, initialAttachments: const []),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'Hello there');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump(); // the request is now in flight, unresolved

    // A second attempt — a rapid double-tap, or a retry after what looks
    // like a timeout — must be ignored while the first is still pending.
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();

    expect(repository.createTicketAttachmentCalls, hasLength(1));

    repository.pendingCreateTicketCompleter!.complete(
      _thread(id: 42, number: 'TKT-42', description: 'Hello there'),
    );
    await tester.pumpAndSettle();

    expect(repository.createTicketAttachmentCalls, hasLength(1));
  });

  testWidgets(
    'tapping a category pill before sending reaches the repository as that '
    "category, instead of always defaulting to 'other'",
    (tester) async {
      final repository = _RecordingRepository();

      await tester.pumpWidget(
        _buildTestable(repository: repository, initialAttachments: const []),
      );
      await tester.pump();

      await tester.tap(find.text('Financial'));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'Billing question');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(repository.createTicketCategoryCalls, ['financial']);
    },
  );

  testWidgets(
    'sending is a no-op when the text field is empty, even with attachments '
    'picked — the backend always requires description/reply text, never '
    'attachments alone '
    '(regression: the composer used to allow this, silently failing later '
    'with a misleading generic error instead of just not sending)',
    (tester) async {
      final repository = _RecordingRepository();

      await tester.pumpWidget(
        _buildTestable(
          repository: repository,
          initialAttachments: [_attachment('a.jpg')],
        ),
      );
      await tester.pump();

      // Leave the text field empty and try to send anyway.
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(repository.createTicketAttachmentCalls, isEmpty);
      // The attachment is still there — nothing was silently discarded.
      expect(find.byType(Image), findsOneWidget);
    },
  );

  testWidgets('a PDF attachment shows a document icon, not an image preview', (
    tester,
  ) async {
    final repository = _RecordingRepository();

    await tester.pumpWidget(
      _buildTestable(
        repository: repository,
        initialAttachments: [_pdfAttachment('invoice.pdf')],
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets(
    'sending a PDF alongside text reaches the repository with the pdf mime '
    'type intact',
    (tester) async {
      final repository = _RecordingRepository();

      await tester.pumpWidget(
        _buildTestable(
          repository: repository,
          initialAttachments: [_pdfAttachment('invoice.pdf')],
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'Please see invoice');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      final sent = repository.createTicketAttachmentCalls.single.single;
      expect(sent.fileName, 'invoice.pdf');
      expect(sent.mimeType, 'application/pdf');
    },
  );
}
