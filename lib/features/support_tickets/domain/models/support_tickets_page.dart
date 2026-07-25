import 'support_ticket.dart';

/// One page of the vendor's ticket list, plus whether the backend has more
/// pages beyond it (`meta.current_page < meta.last_page`).
class SupportTicketsPage {
  const SupportTicketsPage({required this.tickets, required this.hasMore});

  final List<SupportTicket> tickets;
  final bool hasMore;
}
