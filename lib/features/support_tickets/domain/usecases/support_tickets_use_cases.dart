import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

import '../contracts/vendor_support_tickets_repository.dart';
import '../models/support_ticket_thread.dart';
import '../models/support_tickets_page.dart';
import '../../application/support_tickets_queries.dart';

class ListSupportTicketsUseCase {
  const ListSupportTicketsUseCase(this._repository);

  final VendorSupportTicketsRepositoryContract _repository;

  Future<AppResult<SupportTicketsPage>> call(ListSupportTicketsQuery query) {
    return guardAppResult(
      () => _repository.listPage(
        page: query.page,
        perPage: query.perPage,
        search: query.search,
        status: query.status,
      ),
    );
  }
}

class ShowSupportTicketUseCase {
  const ShowSupportTicketUseCase(this._repository);

  final VendorSupportTicketsRepositoryContract _repository;

  Future<AppResult<SupportTicketThread>> call(ShowSupportTicketQuery query) {
    return guardAppResult(() => _repository.showTicket(query.ticketId.value));
  }
}

class CreateSupportTicketUseCase {
  const CreateSupportTicketUseCase(this._repository);

  final VendorSupportTicketsRepositoryContract _repository;

  Future<AppResult<SupportTicketThread>> call(
    CreateSupportTicketCommand command,
  ) {
    return guardAppResult(
      () => _repository.createTicket(
        title: command.title,
        description: command.description,
        category: command.category.rawValue,
        attachments: command.attachments,
        idempotencyKey: command.idempotencyKey,
      ),
    );
  }
}

class ReplySupportTicketUseCase {
  const ReplySupportTicketUseCase(this._repository);

  final VendorSupportTicketsRepositoryContract _repository;

  Future<AppResult<SupportTicketThread>> call(
    ReplySupportTicketCommand command,
  ) {
    return guardAppResult(
      () => _repository.reply(
        ticketId: command.ticketId.value,
        body: command.body,
      ),
    );
  }
}

class DownloadSupportTicketAttachmentUseCase {
  const DownloadSupportTicketAttachmentUseCase(this._repository);

  final VendorSupportTicketsRepositoryContract _repository;

  Future<AppResult<List<int>>> call(
    DownloadSupportTicketAttachmentQuery query,
  ) {
    return guardAppResult(
      () => _repository.downloadAttachmentBytes(query.downloadUrl),
    );
  }
}
