import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/pending_attachment.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_category.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_reply.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_thread.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_tickets_page.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/controllers/support_tickets_controller.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/widgets/chat_input_bar.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/controllers/ticket_chat_provider.dart';

class _RecordingRepository implements VendorSupportTicketsRepositoryImpl {
  _RecordingRepository({this.status = SupportTicketStatus.pending});

  final SupportTicketStatus status;
  final List<String> replyCalls = [];

  Completer<SupportTicketThread>? pendingReplyCompleter;

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
    String? idempotencyKey,
  }) async => throw UnsupportedError('the chat composer never creates tickets');

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async => const SupportTicketsPage(tickets: [], hasMore: false);

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async =>
      _thread(id: ticketId, status: status);

  @override
  Future<SupportTicketThread> reply({
    required int ticketId,
    required String body,
  }) async {
    replyCalls.add(body);
    final completer = pendingReplyCompleter;
    if (completer != null) {
      return completer.future;
    }
    return _thread(id: ticketId, status: status, replies: [body]);
  }

  @override
  Future<List<int>> downloadAttachmentBytes(String url) async => const [];

  @override
  void dispose() {}
}

SupportTicketThread _thread({
  required int id,
  String number = '',
  String description = '',
  SupportTicketStatus status = SupportTicketStatus.pending,
  List<String> replies = const [],
}) {
  return SupportTicketThread(
    id: id,
    number: number,
    description: description,
    status: status,
    category: SupportTicketCategory.other,
    repliesCount: replies.length,
    replies: [
      for (final body in replies)
        SupportTicketReply(body: body, sender: ChatSender.me),
    ],
  );
}

const _ticket = SupportTicket(id: 7, number: '1207', preview: 'Issue');

Widget _buildTestable(_RecordingRepository repository) {
  return ProviderScope(
    overrides: [
      vendorSupportTicketsRepositoryProvider.overrideWith((ref) => repository),
      ticketChatProvider.overrideWith(() => TicketChatNotifier(_ticket)),
      ticketChatComposerProvider.overrideWith(TicketChatComposerController.new),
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
  testWidgets('the send control exposes its localized tooltip', (tester) async {
    await tester.pumpWidget(_buildTestable(_RecordingRepository()));
    await tester.pump();

    expect(find.byTooltip('Send message'), findsOneWidget);
  });

  testWidgets(
    'the composer no longer offers attachments or a category — both moved to '
    'the create-ticket form, and the backend only accepts them there',
    (tester) async {
      await tester.pumpWidget(_buildTestable(_RecordingRepository()));
      await tester.pump();

      expect(find.byTooltip('Attach file'), findsNothing);
      expect(find.text('Financial'), findsNothing);
    },
  );

  testWidgets('sending reaches the repository as a reply on this ticket', (
    tester,
  ) async {
    final repository = _RecordingRepository();

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'Any update?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(repository.replyCalls, ['Any update?']);
  });

  testWidgets(
    'a second send attempt while one is still in flight is a no-op, '
    'preventing a duplicate reply',
    (tester) async {
      final repository = _RecordingRepository()
        ..pendingReplyCompleter = Completer<SupportTicketThread>();

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'Hello there');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump(); // the request is now in flight, unresolved

      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();

      expect(repository.replyCalls, hasLength(1));

      repository.pendingReplyCompleter!.complete(
        _thread(id: 7, number: '1207', replies: const ['Hello there']),
      );
      await tester.pumpAndSettle();

      expect(repository.replyCalls, hasLength(1));
    },
  );

  testWidgets('sending is a no-op when the text field is empty', (
    tester,
  ) async {
    final repository = _RecordingRepository();

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pump();

    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(repository.replyCalls, isEmpty);
  });

  testWidgets(
    'a closed ticket replaces the composer with the read-only notice, so no '
    'reply the backend would reject can even be typed',
    (tester) async {
      final repository = _RecordingRepository(
        status: SupportTicketStatus.closed,
      );

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsNothing);
      expect(
        find.text('This ticket is closed and can no longer receive replies.'),
        findsOneWidget,
      );
    },
  );
}
