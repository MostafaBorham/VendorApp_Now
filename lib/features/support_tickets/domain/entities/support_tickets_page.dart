import 'support_ticket.dart';
import 'support_tickets_stats.dart';

/// One page of the vendor's ticket list, plus whether the backend has more
/// pages beyond it (`meta.current_page < meta.last_page`) and the per-status
/// counts returned alongside it.
class SupportTicketsPage {
  const SupportTicketsPage({
    required this.tickets,
    required this.hasMore,
    this.stats,
  });

  final List<SupportTicket> tickets;
  final bool hasMore;
  final SupportTicketsStats? stats;
}
