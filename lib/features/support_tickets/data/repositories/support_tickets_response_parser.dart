library;

import '../../domain/exceptions/vendor_support_tickets_exception.dart';
import '../../domain/models/chat_message.dart';
import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_ticket_attachment.dart';
import '../../domain/models/support_ticket_category.dart';
import '../../domain/models/support_ticket_reply.dart';
import '../../domain/models/support_ticket_thread.dart';
import '../../domain/models/support_tickets_stats.dart';
import '../../domain/utils/support_ticket_text.dart';
import '../mappers/support_ticket_payload_mapper.dart';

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
            .map(SupportTicketPayloadMapper.ticketFromMap)
            .toList()
      : const <SupportTicket>[];

  final meta = data?['meta'];
  final hasMore = meta is Map<String, dynamic>
      ? asInt(meta['current_page']) < asInt(meta['last_page'])
      : false;

  final rawStats = data?['stats'];
  final stats = rawStats is Map<String, dynamic>
      ? SupportTicketPayloadMapper.statsFromMap(rawStats)
      : null;

  return ParsedTicketsListResponse(
    tickets: tickets,
    hasMore: hasMore,
    stats: stats,
  );
}

SupportTicketThread parseTicketThread(Object? responseData) {
  final data = responseData is Map<String, dynamic> ? responseData : null;
  final rawTicket = data?['ticket'];
  if (rawTicket is! Map<String, dynamic>) {
    throw const VendorSupportTicketsException();
  }
  return SupportTicketThread(
    id: asInt(rawTicket['id']),
    number: _readTicketNumber(rawTicket),
    description: _readDescription(rawTicket),
    status: SupportTicketStatus.fromRaw(rawTicket['status']),
    category: SupportTicketCategory.fromRaw(rawTicket['category']),
    repliesCount: asInt(rawTicket['replies_count']),
    attachments: _parseAttachments(rawTicket['attachments']),
    replies: _parseReplies(rawTicket['replies']),
  );
}

String _readTicketNumber(Map<String, dynamic> rawTicket) {
  final ticketNumber = rawTicket['ticket_number'];
  return ticketNumber is String ? ticketNumber : '$ticketNumber';
}

String _readDescription(Map<String, dynamic> rawTicket) {
  final description = rawTicket['description'];
  return description is String ? description : '';
}

List<SupportTicketAttachment> _parseAttachments(Object? rawAttachments) {
  return rawAttachments is List
      ? rawAttachments
            .whereType<Map<String, dynamic>>()
            .map(SupportTicketPayloadMapper.attachmentFromMap)
            .toList()
      : const <SupportTicketAttachment>[];
}

List<SupportTicketReply> _parseReplies(Object? rawReplies) {
  if (rawReplies is! List) {
    return const <SupportTicketReply>[];
  }

  return rawReplies.whereType<Map<String, dynamic>>().map((reply) {
    final sender = reply['sender'];
    final senderType = sender is Map<String, dynamic> ? sender['type'] : null;

    return SupportTicketReply(
      body: reply['body'] is String ? (reply['body'] as String).trim() : '',
      sender: senderType == 'admin' ? ChatSender.support : ChatSender.me,
    );
  }).toList();
}
