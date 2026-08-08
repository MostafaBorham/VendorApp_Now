import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/chat_message.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/pending_attachment.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_category.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_reply.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_thread.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_tickets_page.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/screens/ticket_chat_screen.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/controllers/support_tickets_controller.dart';

class _FakeVendorSupportTicketsRepository
    implements VendorSupportTicketsRepositoryImpl {
  _FakeVendorSupportTicketsRepository(this._tickets);

  final Map<int, SupportTicketThread> _tickets;
  int _nextId = 1000;

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async {
    return const SupportTicketsPage(tickets: [], hasMore: false);
  }

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async {
    return _tickets[ticketId] ?? _thread(id: ticketId);
  }

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
    String? idempotencyKey,
  }) async {
    final id = _nextId++;
    final ticket = _thread(id: id, number: 'TKT-$id', description: description);
    _tickets[id] = ticket;
    return ticket;
  }

  @override
  Future<List<int>> downloadAttachmentBytes(String url) async {
    return const [];
  }

  @override
  Future<SupportTicketThread> reply({
    required int ticketId,
    required String body,
  }) async {
    final base = _tickets[ticketId] ?? _thread(id: ticketId);
    final updated = SupportTicketThread(
      id: base.id,
      number: base.number,
      description: base.description,
      status: base.status,
      category: base.category,
      repliesCount: base.repliesCount + 1,
      attachments: base.attachments,
      replies: [
        ...base.replies,
        SupportTicketReply(body: body, sender: ChatSender.me),
      ],
    );
    _tickets[ticketId] = updated;
    return updated;
  }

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

Widget _buildTestable({
  required VendorSupportTicketsRepositoryImpl repository,
  required SupportTicket ticket,
}) {
  return ProviderScope(
    overrides: [
      vendorSupportTicketsRepositoryProvider.overrideWith((ref) => repository),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: TicketChatScreen(ticket: ticket),
    ),
  );
}

void main() {
  testWidgets('a known ticket renders its own preview as the first message', (
    tester,
  ) async {
    final repository = _FakeVendorSupportTicketsRepository({
      1: _thread(id: 1, number: '1201', description: 'Issue about order A'),
    });
    const ticket = SupportTicket(
      id: 1,
      number: '1201',
      preview: 'Issue about order A',
    );

    await tester.pumpWidget(
      _buildTestable(repository: repository, ticket: ticket),
    );
    await tester.pump();

    expect(find.text('Issue about order A'), findsOneWidget);
  });

  testWidgets('the header carries the ticket number and its current status', (
    tester,
  ) async {
    final repository = _FakeVendorSupportTicketsRepository({
      1: _thread(id: 1, number: '1201', description: 'Issue about order A'),
    });
    const ticket = SupportTicket(
      id: 1,
      number: '1201',
      preview: 'Issue about order A',
    );

    await tester.pumpWidget(
      _buildTestable(repository: repository, ticket: ticket),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ticket Number 1201#'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
  });

  testWidgets(
    'sending a message in one ticket does not leak into a different ticket '
    'opened afterwards',
    (tester) async {
      final repository = _FakeVendorSupportTicketsRepository({
        1: _thread(id: 1, number: '1201', description: 'Issue A'),
        2: _thread(id: 2, number: '1202', description: 'Issue B'),
      });
      const ticketA = SupportTicket(id: 1, number: '1201', preview: 'Issue A');
      const ticketB = SupportTicket(id: 2, number: '1202', preview: 'Issue B');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            vendorSupportTicketsRepositoryProvider.overrideWith(
              (ref) => repository,
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const Scaffold(body: SizedBox.shrink()),
          ),
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));

      navigator.push(
        MaterialPageRoute(builder: (_) => TicketChatScreen(ticket: ticketA)),
      );
      await tester.pumpAndSettle();
      await tester.pump();

      await tester.enterText(
        find.byType(TextField),
        'A note only for ticket A',
      );
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect(find.text('A note only for ticket A'), findsOneWidget);

      // Pop back and open a *different* ticket — a genuinely fresh screen,
      // the way tapping a different row in SupportTicketsScreen does.
      navigator.pop();
      await tester.pumpAndSettle();

      navigator.push(
        MaterialPageRoute(builder: (_) => TicketChatScreen(ticket: ticketB)),
      );
      await tester.pumpAndSettle();
      await tester.pump();

      expect(find.text('A note only for ticket A'), findsNothing);
      expect(find.text('Issue B'), findsOneWidget);
    },
  );
}
