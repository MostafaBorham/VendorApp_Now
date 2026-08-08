import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';

import '../../domain/entities/support_ticket.dart';
import '../../domain/entities/support_ticket_attachment.dart';
import '../../domain/entities/support_ticket_category.dart';
import '../../domain/entities/support_tickets_stats.dart';
import '../../domain/utils/support_ticket_text.dart';

class SupportTicketPayloadMapper {
  static SupportTicket ticketFromMap(Map<String, dynamic> json) {
    final id = json['id'];
    final ticketNumber = json['ticket_number'];
    final description = json['description'];
    final title = json['title'];
    final repliesCount = json['replies_count'];

    final previewSource =
        (description is String && description.trim().isNotEmpty)
        ? description
        : (title is String ? title : '');

    return SupportTicket(
      id: coerceInt(id),
      number: ticketNumber is String ? ticketNumber : '$ticketNumber',
      preview: sanitizeDescriptionText(previewSource),
      status: SupportTicketStatus.fromRaw(json['status']),
      category: SupportTicketCategory.fromRaw(json['category']),
      repliesCount: coerceInt(repliesCount),
    );
  }

  static SupportTicketsStats statsFromMap(Map<String, dynamic> json) {
    return SupportTicketsStats(
      total: coerceInt(json['total']),
      pending: coerceInt(json['pending']),
      processing: coerceInt(json['processing']),
      underReview: coerceInt(json['under_review']),
      closed: coerceInt(json['closed']),
    );
  }

  static SupportTicketAttachment attachmentFromMap(Map<String, dynamic> json) {
    final id = json['id'];
    final downloadUrl = json['download_url'];
    final originalName = json['original_name'];
    final mimeType = json['mime_type'];
    final size = json['size'];

    return SupportTicketAttachment(
      id: coerceInt(id),
      originalName: originalName is String ? originalName : 'attachment',
      mimeType: mimeType is String ? mimeType : null,
      downloadUrl: downloadUrl is String ? downloadUrl : '',
      sizeInBytes: size == null ? null : coerceInt(size),
    );
  }
}
