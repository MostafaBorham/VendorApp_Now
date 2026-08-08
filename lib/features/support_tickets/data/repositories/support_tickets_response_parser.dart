library;

import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';

import '../../domain/exceptions/vendor_support_tickets_exception.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/entities/support_ticket_attachment.dart';
import '../../domain/entities/support_ticket_category.dart';
import '../../domain/entities/support_ticket_reply.dart';
import '../../domain/entities/support_ticket_thread.dart';
import '../../domain/entities/support_tickets_stats.dart';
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
  if (data == null) {
    throw const VendorSupportTicketsException(
      'Invalid support tickets response.',
      500,
    );
  }

  final rawTickets = data['tickets'];
  final rawList = rawTickets is List
      ? rawTickets
      : rawTickets is Map<String, dynamic>
      ? rawTickets['data']
      : null;
  if (rawList is! List) {
    throw const VendorSupportTicketsException(
      'Invalid support tickets response.',
      500,
    );
  }

  final tickets = rawList
      .map<Map<String, dynamic>>((item) {
        if (item is! Map<String, dynamic>) {
          throw const VendorSupportTicketsException(
            'Invalid support tickets response.',
            500,
          );
        }
        return item;
      })
      .map(SupportTicketPayloadMapper.ticketFromMap)
      .toList();

  final meta = data['meta'];
  if (meta is! Map<String, dynamic>) {
    throw const VendorSupportTicketsException(
      'Invalid support tickets response.',
      500,
    );
  }
  final hasMore =
      coerceInt(meta['current_page']) < coerceInt(meta['last_page']);

  final rawStats = data['stats'];
  final stats = rawStats == null
      ? null
      : rawStats is Map<String, dynamic>
      ? SupportTicketPayloadMapper.statsFromMap(rawStats)
      : throw const VendorSupportTicketsException(
          'Invalid support tickets response.',
          500,
        );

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
    id: coerceInt(rawTicket['id']),
    number: _readTicketNumber(rawTicket),
    description: _readDescription(rawTicket),
    status: SupportTicketStatus.fromRaw(rawTicket['status']),
    category: SupportTicketCategory.fromRaw(rawTicket['category']),
    repliesCount: coerceInt(rawTicket['replies_count']),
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
