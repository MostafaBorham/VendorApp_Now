import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/pending_attachment.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_ticket_category.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_ticket_thread.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_tickets_page.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/models/support_tickets_stats.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/pages/support_tickets_screen.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/providers/support_tickets_provider.dart';

class _FakeVendorSupportTicketsRepository
    implements VendorSupportTicketsRepository {
  _FakeVendorSupportTicketsRepository({
    this.page = const SupportTicketsPage(tickets: [], hasMore: false),
    this.error,
    this.pageForFilters,
  });

  final SupportTicketsPage page;
  Object? error;

  final SupportTicketsPage Function(String search, SupportTicketStatus? status)?
  pageForFilters;

  final List<({String search, SupportTicketStatus? status})> calls = [];

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async {
    calls.add((search: search, status: status));
    if (error != null) throw error!;
    return pageForFilters?.call(search, status) ?? this.page;
  }

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async =>
      _thread(id: ticketId);

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
    String? idempotencyKey,
  }) async => _thread(id: 1, number: '1', description: description);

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

Widget _buildTestable(VendorSupportTicketsRepository repository) {
  return ProviderScope(
    overrides: [
      vendorSupportTicketsRepositoryProvider.overrideWith((ref) => repository),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const SupportTicketsScreen(),
    ),
  );
}

void main() {
  testWidgets('renders every ticket returned by the repository', (
    tester,
  ) async {
    final repository = _FakeVendorSupportTicketsRepository(
      page: const SupportTicketsPage(
        tickets: [
          SupportTicket(id: 1, number: '1001', preview: 'First issue'),
          SupportTicket(id: 2, number: '1002', preview: 'Second issue'),
        ],
        hasMore: false,
      ),
    );

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(find.text('First issue'), findsOneWidget);
    expect(find.text('Second issue'), findsOneWidget);
  });

  testWidgets('shows an empty-state message when there are no tickets', (
    tester,
  ) async {
    final repository = _FakeVendorSupportTicketsRepository();

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(
      find.text("You haven't opened any support tickets yet."),
      findsOneWidget,
    );
  });

  testWidgets('shows a retry button when loading the list fails', (
    tester,
  ) async {
    final repository = _FakeVendorSupportTicketsRepository(
      error: Exception('network down'),
    );

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(
      find.text('Unable to load support tickets. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('the "Create New Ticket" button is always available', (
    tester,
  ) async {
    final repository = _FakeVendorSupportTicketsRepository();

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(find.text('Create New Ticket'), findsOneWidget);
  });

  testWidgets(
    'typing in the search field does not re-query until the debounce window '
    'elapses, then reaches the repository with the typed text',
    (tester) async {
      final repository = _FakeVendorSupportTicketsRepository();

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();
      // The initial page-1 load already made one call with no filters.
      expect(repository.calls.single.search, '');

      await tester.enterText(find.byType(TextField), 'refund');
      await tester.pump(const Duration(milliseconds: 100));
      expect(repository.calls, hasLength(1)); // still just the initial load

      await tester.pump(const Duration(milliseconds: 250));
      expect(repository.calls.last.search, 'refund');
    },
  );

  testWidgets('tapping a status filter pill re-queries with that status', (
    tester,
  ) async {
    final repository = _FakeVendorSupportTicketsRepository();

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Closed'));
    await tester.pumpAndSettle();

    expect(repository.calls.last.status, SupportTicketStatus.closed);
  });

  testWidgets(
    'shows the "no results" message (not the "never opened any" message) '
    'when a filter excludes every ticket',
    (tester) async {
      final repository = _FakeVendorSupportTicketsRepository(
        pageForFilters: (search, status) => status == SupportTicketStatus.closed
            ? const SupportTicketsPage(tickets: [], hasMore: false)
            : const SupportTicketsPage(
                tickets: [
                  SupportTicket(id: 1, number: '1001', preview: 'Open issue'),
                ],
                hasMore: false,
              ),
      );

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();
      expect(find.text('Open issue'), findsOneWidget);

      await tester.tap(find.text('Closed'));
      await tester.pumpAndSettle();

      expect(
        find.text('No tickets match your search or filter.'),
        findsOneWidget,
      );
      expect(
        find.text("You haven't opened any support tickets yet."),
        findsNothing,
      );
    },
  );

  testWidgets(
    'keeps showing the last unfiltered stats snapshot on every pill once a '
    'status filter is applied, instead of the filtered response that zeroes '
    'out every status but the selected one '
    "(VendorSupportTicketStatsQuery applies the same status filter as the "
    'list query itself, so a filtered fetch is only ever accurate for the '
    'one status requested)',
    (tester) async {
      final repository = _FakeVendorSupportTicketsRepository(
        pageForFilters: (search, status) => SupportTicketsPage(
          tickets: const [],
          hasMore: false,
          stats: status == null
              ? const SupportTicketsStats(
                  total: 5,
                  pending: 2,
                  processing: 1,
                  underReview: 1,
                  closed: 1,
                )
              : const SupportTicketsStats(
                  total: 1,
                  pending: 0,
                  processing: 0,
                  underReview: 0,
                  closed: 1,
                ),
        ),
      );

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(find.text('Pending (2)'), findsOneWidget);
      expect(find.text('Closed (1)'), findsOneWidget);

      await tester.ensureVisible(find.text('Closed (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Closed (1)'));
      await tester.pumpAndSettle();

      expect(repository.calls.last.status, SupportTicketStatus.closed);

      expect(find.text('Pending (2)'), findsOneWidget);
      expect(find.text('Pending (0)'), findsNothing);
    },
  );

  testWidgets(
    'retry clears the local search field before rebuilding the provider state',
    (tester) async {
      final repository = _FakeVendorSupportTicketsRepository(
        pageForFilters: (search, status) {
          if (search == 'refund') {
            throw Exception('query failed');
          }
          return const SupportTicketsPage(tickets: [], hasMore: false);
        },
      );

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'refund');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('refund'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('refund'), findsNothing);
      expect(repository.calls.last.search, '');
    },
  );
}
