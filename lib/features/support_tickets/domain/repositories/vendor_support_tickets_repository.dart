import '../entities/pending_attachment.dart';
import '../entities/support_ticket.dart';
import '../entities/support_ticket_thread.dart';
import '../entities/support_tickets_page.dart';

abstract interface class VendorSupportTicketsRepository {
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
