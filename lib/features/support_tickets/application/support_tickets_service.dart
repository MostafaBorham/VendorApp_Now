import '../domain/contracts/vendor_support_tickets_repository.dart';
import '../domain/models/pending_attachment.dart';
import '../domain/models/support_ticket.dart';
import '../domain/models/support_ticket_category.dart';
import '../domain/models/support_ticket_thread.dart';
import '../domain/models/support_tickets_page.dart';

class SupportTicketsService {
  const SupportTicketsService(this._repository);

  final VendorSupportTicketsRepositoryContract _repository;

  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) {
    return _repository.listPage(
      page: page,
      perPage: perPage,
      search: search,
      status: status,
    );
  }

  Future<SupportTicketThread> showTicket(int ticketId) {
    return _repository.showTicket(ticketId);
  }

  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    SupportTicketCategory category = SupportTicketCategory.other,
    List<PendingAttachment> attachments = const [],
    String? idempotencyKey,
  }) {
    return _repository.createTicket(
      title: title,
      description: description,
      category: category.rawValue,
      attachments: attachments,
      idempotencyKey: idempotencyKey,
    );
  }

  Future<SupportTicketThread> reply({
    required int ticketId,
    required String body,
  }) {
    return _repository.reply(ticketId: ticketId, body: body);
  }

  Future<List<int>> downloadAttachmentBytes(String url) {
    return _repository.downloadAttachmentBytes(url);
  }
}
