import '../models/pending_attachment.dart';
import '../models/support_ticket.dart';
import '../models/support_ticket_thread.dart';
import '../models/support_tickets_page.dart';

abstract interface class VendorSupportTicketsRepositoryContract {
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  });

  Future<SupportTicketThread> showTicket(int ticketId);

  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
    String? idempotencyKey,
  });

  Future<SupportTicketThread> reply({
    required int ticketId,
    required String body,
  });

  Future<List<int>> downloadAttachmentBytes(String url);
}
