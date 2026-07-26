// ignore_for_file: prefer_initializing_formals

import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/core/session/session_expiry_handler.dart';
import 'package:nowdelivery_vendor_app/core/session/vendor_session_guard.dart';

import '../../../auth/domain/contracts/vendor_session_store.dart';
import '../../domain/contracts/vendor_support_tickets_repository.dart';
import '../../domain/exceptions/vendor_support_tickets_exception.dart';
import '../../domain/models/pending_attachment.dart';
import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_ticket_thread.dart';
import '../../domain/models/support_tickets_page.dart';
import '../datasources/vendor_support_tickets_remote_data_source.dart';
import '../local/support_ticket_seen_store.dart';
import 'attachment_payload_encoder.dart';
import 'support_tickets_response_parser.dart';

class VendorSupportTicketsRepository
    implements VendorSupportTicketsRepositoryContract {
  VendorSupportTicketsRepository({
    VendorSupportTicketsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
    SupportTicketSeenStore? seenStore,
    SessionExpiryHandler? onSessionExpired,
  }) : _remote =
           remoteDataSource ??
           VendorSupportTicketsRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService(),
       _seenStore = seenStore ?? const SupportTicketSeenStore(),
       _onSessionExpired = onSessionExpired;

  final VendorSupportTicketsRemoteDataSource _remote;
  final VendorSessionStore _localStorage;
  final SupportTicketSeenStore _seenStore;
  VendorSessionGuard get _sessionGuard => VendorSessionGuard(
    sessionStore: _localStorage,
    onSessionExpired: _onSessionExpired,
  );

  final Future<void> Function()? _onSessionExpired;

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async {
    final token = await _sessionGuard.requireToken(
      const VendorSupportTicketsException(),
    );

    final response = await _remote.list(
      token: token,
      page: page,
      perPage: perPage,
      search: search,
      status: status?.rawValue,
    );

    if (response.statusCode == 401) {
      await _sessionGuard.notifySessionExpired();
      throw const VendorSupportTicketsException(null, 401);
    }

    if (!response.isSuccess) {
      throw VendorSupportTicketsException(
        _responseMessage(response.body),
        response.statusCode,
      );
    }

    final parsed = parseTicketsListResponse(response.body['data']);

    final seenCounts = await _seenStore.lastSeenRepliesCounts(
      parsed.tickets.map((ticket) => ticket.id),
    );
    final decorated = parsed.tickets
        .map(
          (ticket) => ticket.copyWith(
            unreadCount: (ticket.repliesCount - (seenCounts[ticket.id] ?? 0))
                .clamp(0, ticket.repliesCount),
          ),
        )
        .toList();

    return SupportTicketsPage(
      tickets: decorated,
      hasMore: parsed.hasMore,
      stats: parsed.stats,
    );
  }

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async {
    final token = await _sessionGuard.requireToken(
      const VendorSupportTicketsException(),
    );

    final response = await _remote.show(token: token, ticketId: ticketId);

    if (response.statusCode == 401) {
      await _sessionGuard.notifySessionExpired();
      throw const VendorSupportTicketsException(null, 401);
    }

    if (!response.isSuccess) {
      throw VendorSupportTicketsException(
        _responseMessage(response.body),
        response.statusCode,
      );
    }

    final ticket = parseTicketThread(response.body['data']);
    await _markSeen(ticket.id, ticket.repliesCount);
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
    final token = await _sessionGuard.requireToken(
      const VendorSupportTicketsException(),
    );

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

    if (response.statusCode == 401) {
      await _sessionGuard.notifySessionExpired();
      throw const VendorSupportTicketsException(null, 401);
    }

    if (!response.isSuccess) {
      throw VendorSupportTicketsException(
        _responseMessage(response.body),
        response.statusCode,
      );
    }

    final ticket = parseTicketThread(response.body['data']);
    await _markSeen(ticket.id, ticket.repliesCount);
    return ticket;
  }

  @override
  Future<SupportTicketThread> reply({
    required int ticketId,
    required String body,
  }) async {
    final token = await _sessionGuard.requireToken(
      const VendorSupportTicketsException(),
    );

    final response = await _remote.reply(
      token: token,
      ticketId: ticketId,
      body: body,
    );

    if (response.statusCode == 401) {
      await _sessionGuard.notifySessionExpired();
      throw const VendorSupportTicketsException(null, 401);
    }

    if (!response.isSuccess) {
      throw VendorSupportTicketsException(
        _responseMessage(response.body),
        response.statusCode,
      );
    }

    final ticket = parseTicketThread(response.body['data']);
    await _markSeen(ticket.id, ticket.repliesCount);
    return ticket;
  }

  @override
  Future<List<int>> downloadAttachmentBytes(String url) async {
    final token = await _sessionGuard.requireToken(
      const VendorSupportTicketsException(),
    );

    try {
      return await _remote.download(token: token, url: url);
    } on VendorSupportTicketsException catch (error) {
      if (error.statusCode == 401) {
        await _sessionGuard.notifySessionExpired();
      }
      rethrow;
    }
  }

  Future<void> _markSeen(int ticketId, int repliesCount) {
    return _seenStore.markSeen(ticketId, repliesCount);
  }

  String? _responseMessage(Map<String, dynamic> body) {
    final message = body['message'];
    return message is String ? message : null;
  }

  void dispose() => _remote.dispose();
}
