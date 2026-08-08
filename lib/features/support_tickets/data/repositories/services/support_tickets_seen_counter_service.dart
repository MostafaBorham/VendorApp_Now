import 'package:nowdelivery_vendor_app/features/support_tickets/data/local/support_ticket_seen_store.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_tickets_page.dart';

class SupportTicketsSeenCounterService {
  const SupportTicketsSeenCounterService({required this.seenStore});

  final SupportTicketSeenStore seenStore;

  Future<SupportTicketsPage> decoratePage(SupportTicketsPage page) async {
    final seenCounts = await seenStore.lastSeenRepliesCounts(
      page.tickets.map((ticket) => ticket.id),
    );

    final decoratedTickets = page.tickets
        .map(
          (ticket) => ticket.copyWith(
            unreadCount: (ticket.repliesCount - (seenCounts[ticket.id] ?? 0))
                .clamp(0, ticket.repliesCount),
          ),
        )
        .toList(growable: false);

    return SupportTicketsPage(
      tickets: decoratedTickets,
      hasMore: page.hasMore,
      stats: page.stats,
    );
  }

  Future<void> markSeen({required int ticketId, required int repliesCount}) {
    return seenStore.markSeen(ticketId, repliesCount);
  }
}
