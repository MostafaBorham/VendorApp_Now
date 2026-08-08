import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_category.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_thread.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_tickets_page.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/screens/support_tickets_screen.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/controllers/support_tickets_controller.dart';

/// The first page resolves immediately (with `hasMore: true`); every
/// subsequent page waits on [loadMoreCompleter] — lets a test pop the
/// screen while `loadMore()`'s request is still in flight, deterministically.
class _SlowLoadMoreRepository implements VendorSupportTicketsRepositoryImpl {
  final Completer<SupportTicketsPage> loadMoreCompleter =
      Completer<SupportTicketsPage>();

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) {
    if (page == 1) {
      return Future.value(
        const SupportTicketsPage(
          tickets: [SupportTicket(id: 1, number: '1001', preview: 'First')],
          hasMore: true,
        ),
      );
    }
    return loadMoreCompleter.future;
  }

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async =>
      _thread(id: ticketId);

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List attachments = const [],
    String? idempotencyKey,
  }) async => _thread(id: 1, description: description);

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

class _OutOfOrderSearchRepository implements VendorSupportTicketsRepositoryImpl {
  final Map<String, Completer<SupportTicketsPage>> _completers = {};

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) {
    if (page == 1 && search.isEmpty && status == null) {
      return Future.value(
        const SupportTicketsPage(tickets: [], hasMore: false),
      );
    }

    return (_completers[search] ??= Completer<SupportTicketsPage>()).future;
  }

  void completeSearch(String search, String preview) {
    _completers[search]!.complete(
      SupportTicketsPage(
        tickets: [
          SupportTicket(
            id: preview.hashCode,
            number: preview,
            preview: preview,
          ),
        ],
        hasMore: false,
      ),
    );
  }

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async =>
      _thread(id: ticketId);

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List attachments = const [],
    String? idempotencyKey,
  }) async => _thread(id: 1, description: description);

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

void main() {
  testWidgets(
    'popping the ticket list while loadMore is still in flight does not '
    'throw once the request later resolves '
    '(regression: SupportTicketsNotifier.loadMore/refresh/updateSearch/'
    'updateStatusFilter had the exact same missing-ref.mounted-guard bug '
    'that was fixed in TicketChatNotifier.sendFromMe, just in the sibling '
    "file — this is fire-and-forget from _onScroll, so there's no other "
    'signal that the screen is gone)',
    (tester) async {
      final repository = _SlowLoadMoreRepository();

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
        MaterialPageRoute(builder: (_) => const SupportTicketsScreen()),
      );
      await tester.pumpAndSettle();

      // Fire-and-forget, exactly like `_onScroll` does — nothing awaits this.
      final context = tester.element(find.byType(SupportTicketsScreen));
      ProviderScope.containerOf(
        context,
      ).read(supportTicketsProvider.notifier).loadMore();
      await tester.pump();

      // Back out while the repository call is still unresolved — this
      // disposes `supportTicketsProvider` (autoDispose, no more listeners).
      navigator.pop();
      await tester.pumpAndSettle();

      // Resolve only now that the screen is gone. Without the `ref.mounted`
      // guard, `loadMore` would try to write to a disposed notifier's
      // `state` here and throw — flutter_test would surface that as a
      // failing test via FlutterError.onError.
      repository.loadMoreCompleter.complete(
        const SupportTicketsPage(tickets: [], hasMore: false),
      );
      await tester.pumpAndSettle();
    },
  );

  test('older search results do not overwrite a newer query when responses '
      'complete out of order', () async {
    final repository = _OutOfOrderSearchRepository();
    final container = ProviderContainer(
      overrides: [
        vendorSupportTicketsRepositoryProvider.overrideWith(
          (ref) => repository,
        ),
      ],
    );
    addTearDown(container.dispose);

    final subscription = container.listen<AsyncValue<SupportTicketsState>>(
      supportTicketsProvider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    await container.read(supportTicketsProvider.future);

    final notifier = container.read(supportTicketsProvider.notifier);
    final first = notifier.updateSearch('old');
    final second = notifier.updateSearch('new');

    repository.completeSearch('new', 'new result');
    await second;

    repository.completeSearch('old', 'old result');
    await first;

    final state = container.read(supportTicketsProvider).value!;
    expect(state.search, 'new');
    expect(state.tickets.single.preview, 'new result');
  });
}
