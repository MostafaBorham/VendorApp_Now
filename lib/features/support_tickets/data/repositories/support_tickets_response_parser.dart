library;

import '../../domain/exceptions/vendor_support_tickets_exception.dart';
import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_tickets_stats.dart';
import '../../domain/utils/support_ticket_text.dart';

class ParsedTicketsListResponse {
  const ParsedTicketsListResponse({
    required this.tickets,
    required this.hasMore,
    required this.stats,
  });

  final List<SupportTicket> tickets;
  final bool hasMore;
  final SupportTicketsStats? stats;
}

ParsedTicketsListResponse parseTicketsListResponse(Object? responseData) {
  final data = responseData is Map<String, dynamic> ? responseData : null;

  final rawTickets = data?['tickets'];
  final rawList = rawTickets is List
      ? rawTickets
      : rawTickets is Map<String, dynamic>
      ? rawTickets['data']
      : null;

  final tickets = rawList is List
      ? rawList
            .whereType<Map<String, dynamic>>()
            .map(SupportTicket.fromJson)
            .toList()
      : const <SupportTicket>[];

  final meta = data?['meta'];
  final hasMore = meta is Map<String, dynamic>
      ? asInt(meta['current_page']) < asInt(meta['last_page'])
      : false;

  final rawStats = data?['stats'];
  final stats = rawStats is Map<String, dynamic>
      ? SupportTicketsStats.fromJson(rawStats)
      : null;

  return ParsedTicketsListResponse(
    tickets: tickets,
    hasMore: hasMore,
    stats: stats,
  );
}

Map<String, dynamic> extractTicketPayload(Object? responseData) {
  final data = responseData is Map<String, dynamic> ? responseData : null;
  final rawTicket = data?['ticket'];
  if (rawTicket is! Map<String, dynamic>) {
    throw const VendorSupportTicketsException();
  }
  return rawTicket;
}
