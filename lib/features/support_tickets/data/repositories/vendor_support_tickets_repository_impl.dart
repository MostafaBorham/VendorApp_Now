import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/core/session/session_expiry_handler.dart';

import '../../../auth/domain/repositories/vendor_session_store.dart';
import '../../domain/repositories/vendor_support_tickets_repository.dart';
import '../../domain/entities/pending_attachment.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/entities/support_ticket_thread.dart';
import '../../domain/entities/support_tickets_page.dart';
import '../datasources/vendor_support_tickets_remote_data_source.dart';
import '../local/support_ticket_seen_store.dart';
import 'attachment_payload_encoder.dart';
import 'services/support_tickets_repository_response_mapper.dart';
import 'services/support_tickets_seen_counter_service.dart';
import 'services/support_tickets_session_guard_adapter.dart';

class VendorSupportTicketsRepositoryImpl
    implements VendorSupportTicketsRepository {
  VendorSupportTicketsRepositoryImpl({
    VendorSupportTicketsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
    SupportTicketSeenStore? seenStore,
    SessionExpiryHandler? onSessionExpired,
  }) : this._(
         remote:
             remoteDataSource ??
             VendorSupportTicketsRemoteDataSource(client: client),
         localStorage: localStorage ?? LocalStorageService(),
         seenStore: seenStore ?? const SupportTicketSeenStore(),
         onSessionExpired: onSessionExpired,
       );

  VendorSupportTicketsRepositoryImpl._({
    required this._remote,
    required this._localStorage,
    required this._seenStore,
    required this._onSessionExpired,
  });

  final VendorSupportTicketsRemoteDataSource _remote;
  final VendorSessionStore _localStorage;
  final SupportTicketSeenStore _seenStore;
  final Future<void> Function()? _onSessionExpired;

  SupportTicketsSessionGuardAdapter get _sessionGuard =>
      SupportTicketsSessionGuardAdapter(
        sessionStore: _localStorage,
        onSessionExpired: _onSessionExpired,
      );

  SupportTicketsSeenCounterService get _seenCounterService =>
      SupportTicketsSeenCounterService(seenStore: _seenStore);

  SupportTicketsRepositoryResponseMapper get _responseMapper =>
      const SupportTicketsRepositoryResponseMapper();

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async {
    final token = await _sessionGuard.requireToken();

    final response = await _remote.list(
      token: token,
      page: page,
      perPage: perPage,
      search: search,
      status: status?.rawValue,
    );

    await _sessionGuard.handleUnauthorizedStatus(response.statusCode);
    final pageResult = _responseMapper.mapPage(response);
    return _seenCounterService.decoratePage(pageResult);
  }

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async {
    final token = await _sessionGuard.requireToken();

    final response = await _remote.show(token: token, ticketId: ticketId);

    await _sessionGuard.handleUnauthorizedStatus(response.statusCode);
    final ticket = _responseMapper.mapThread(response);
    await _seenCounterService.markSeen(
      ticketId: ticket.id,
      repliesCount: ticket.repliesCount,
    );
    return ticket;
  }

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
    // Sent so the backend *can* de-duplicate a retried create — the ticket
    // endpoint doesn't currently check it, so this alone doesn't fully
    // close the "client timed out after the server already created the
    // ticket" gap, but it's the client-side half of the same
    // idempotency-key pattern this backend already uses for payments
    // (`App\Modules\Payments\Domain\Models\IdempotencyKey`), ready for the
    // backend to opt this endpoint into the same protection.
    String? idempotencyKey,
  }) async {
    final token = await _sessionGuard.requireToken();

    final attachmentPayloads = await encodeAttachmentPayloads(attachments);

    final response = await _remote.create(
      token: token,
      payload: {
        'title': title.trim(),
        'description': description.trim(),
        'category': category,
        if (attachmentPayloads.isNotEmpty) 'attachments': attachmentPayloads,
        ...?idempotencyKey == null ? null : {'idempotency_key': idempotencyKey},
      },
    );

    await _sessionGuard.handleUnauthorizedStatus(response.statusCode);
    final ticket = _responseMapper.mapThread(response);
    await _seenCounterService.markSeen(
      ticketId: ticket.id,
      repliesCount: ticket.repliesCount,
    );
    return ticket;
  }

  @override
  Future<SupportTicketThread> reply({
    required int ticketId,
    required String body,
  }) async {
    final token = await _sessionGuard.requireToken();

    final response = await _remote.reply(
      token: token,
      ticketId: ticketId,
      body: body,
    );

    await _sessionGuard.handleUnauthorizedStatus(response.statusCode);
    final ticket = _responseMapper.mapThread(response);
    await _seenCounterService.markSeen(
      ticketId: ticket.id,
      repliesCount: ticket.repliesCount,
    );
    return ticket;
  }

  @override
  Future<List<int>> downloadAttachmentBytes(String url) async {
    return _sessionGuard.guardDownload(
      (token) => _remote.download(token: token, url: url),
    );
  }

  void dispose() => _remote.dispose();
}
