import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/pending_attachment.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_thread.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_tickets_page.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_tickets_stats.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/controllers/support_tickets_controller.dart';

class _StatsRepository implements VendorSupportTicketsRepositoryImpl {
  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async => SupportTicketsPage(
    tickets: const [],
    hasMore: false,
    // VendorSupportTicketStatsQuery applies the same status filter as the
    // list query, so a filtered fetch is only ever accurate for the one
    // status requested.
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
  );

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async =>
      throw UnimplementedError();

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
    String? idempotencyKey,
  }) async => throw UnimplementedError();

  @override
  Future<SupportTicketThread> reply({
    required int ticketId,
    required String body,
  }) async => throw UnimplementedError();

  @override
  Future<List<int>> downloadAttachmentBytes(String url) async => const [];

  @override
  void dispose() {}
}

void main() {
  test(
    'keeps the last unfiltered stats snapshot once a status filter is '
    'applied, instead of the filtered response that zeroes out every status '
    'but the selected one',
    () async {
      final container = ProviderContainer(
        overrides: [
          vendorSupportTicketsRepositoryProvider.overrideWith(
            (ref) => _StatsRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(supportTicketsProvider.future);
      expect(container.read(supportTicketsProvider).value?.stats?.pending, 2);

      await container
          .read(supportTicketsProvider.notifier)
          .updateStatusFilter(SupportTicketStatus.closed);

      final stats = container.read(supportTicketsProvider).value?.stats;
      expect(stats?.pending, 2, reason: 'the unfiltered snapshot is kept');
      expect(stats?.total, 5);
    },
  );

  test(
    'vendorSupportTicketsRepositoryProvider stays alive across reads with no '
    'active watcher (regression: as an autoDispose provider, it used to get '
    'torn down — closing its http.Client — right after being ref.read() from '
    "a Notifier method, since a Notifier can't ref.watch() outside build(). "
    'That raced with slower requests, e.g. multi-image uploads, and surfaced '
    'as "HTTP request failed. Client is already closed.")',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final first = container.read(vendorSupportTicketsRepositoryProvider);

      // Give any autoDispose GC timer the same window it would have had
      // between a Notifier method reading the repository and awaiting a
      // slow network call on it.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final second = container.read(vendorSupportTicketsRepositoryProvider);
      expect(identical(first, second), isTrue);
    },
  );
}
