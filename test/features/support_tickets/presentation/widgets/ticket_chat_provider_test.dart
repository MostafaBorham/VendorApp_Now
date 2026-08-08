import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/pending_attachment.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_category.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_thread.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_tickets_page.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/screens/ticket_chat_screen.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/controllers/support_tickets_controller.dart';

/// A repository whose `reply` only resolves once the test tells it to — lets a
/// test pop the screen while the request is still in flight, deterministically,
/// the way a vendor backing out mid-send would.
class _SlowRepository implements VendorSupportTicketsRepositoryImpl {
  final Completer<SupportTicketThread> replyCompleter =
      Completer<SupportTicketThread>();

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
    String? idempotencyKey,
  }) async => throw UnsupportedError('the chat screen never creates tickets');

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
  }) => replyCompleter.future;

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

void main() {
  testWidgets(
    'popping the chat screen while a send is still in flight does not '
    'throw once the request later resolves '
    '(regression: TicketChatNotifier.sendFromMe used to write to `state` '
    "after the screen's ProviderScope was already disposed, throwing an "
    'unhandled UnmountedRefException)',
    (tester) async {
      final repository = _SlowRepository();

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
        MaterialPageRoute(
          builder: (_) => const TicketChatScreen(
            ticket: SupportTicket(id: 1, number: '1001', preview: 'Issue'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Hello there');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump(); // the reply request is now in flight

      // Back out while the repository call is still unresolved — this
      // disposes TicketChatScreen's nested ProviderScope, and with it
      // ticketChatProvider, while sendFromMe's await is still pending.
      navigator.pop();
      await tester.pumpAndSettle();

      // Resolve the request only now that the screen is gone. Without the
      // `ref.mounted` guards, `sendFromMe` would try to write to a disposed
      // Notifier's `state` here and throw — which flutter_test would
      // surface as a failing test via FlutterError.onError.
      repository.replyCompleter.complete(
        _thread(id: 1, number: '1001', description: 'Hello there'),
      );
      await tester.pumpAndSettle();
    },
  );
}
