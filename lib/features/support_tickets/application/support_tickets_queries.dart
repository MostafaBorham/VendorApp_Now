import 'package:nowdelivery_vendor_app/core/value_objects.dart';

import '../domain/models/pending_attachment.dart';
import '../domain/models/support_ticket.dart';
import '../domain/models/support_ticket_category.dart';

class ListSupportTicketsQuery {
  const ListSupportTicketsQuery({
    this.page = 1,
    this.perPage = 20,
    this.search = '',
    this.status,
  });

  final int page;
  final int perPage;
  final String search;
  final SupportTicketStatus? status;
}

class ShowSupportTicketQuery {
  const ShowSupportTicketQuery(this.ticketId);

  final TicketId ticketId;
}

class CreateSupportTicketCommand {
  const CreateSupportTicketCommand({
    required this.title,
    required this.description,
    this.category = SupportTicketCategory.other,
    this.attachments = const [],
    this.idempotencyKey,
  });

  final String title;
  final String description;
  final SupportTicketCategory category;
  final List<PendingAttachment> attachments;
  final String? idempotencyKey;
}

class ReplySupportTicketCommand {
  const ReplySupportTicketCommand({
    required this.ticketId,
    required this.body,
  });

  final TicketId ticketId;
  final String body;
}

class DownloadSupportTicketAttachmentQuery {
  const DownloadSupportTicketAttachmentQuery(this.downloadUrl);

  final String downloadUrl;
}
