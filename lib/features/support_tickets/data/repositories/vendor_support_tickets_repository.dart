import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../../auth/data/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_support_tickets_exception.dart';
import '../../domain/models/pending_attachment.dart';
import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_tickets_page.dart';
import '../../domain/utils/support_ticket_text.dart';
import '../datasources/vendor_support_tickets_remote_data_source.dart';
import '../local/support_ticket_seen_store.dart';
import 'attachment_payload_encoder.dart';
import 'support_tickets_response_parser.dart';

class VendorSupportTicketsRepository {
  VendorSupportTicketsRepository({
    VendorSupportTicketsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
    SupportTicketSeenStore? seenStore,
  }) : _remote =
           remoteDataSource ??
           VendorSupportTicketsRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService(),
       _seenStore = seenStore ?? const SupportTicketSeenStore();

  final VendorSupportTicketsRemoteDataSource _remote;
  final VendorSessionStore _localStorage;
  final SupportTicketSeenStore _seenStore;

  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorSupportTicketsException();
    }

    final response = await _remote.list(
      token: token,
      page: page,
      perPage: perPage,
      search: search,
      status: status?.rawValue,
    );

    if (response.statusCode == 401) {
      SessionExpiryBus.notifyExpired();
      throw const VendorSupportTicketsException();
    }

    if (!response.isSuccess) {
      throw VendorSupportTicketsException(
        response.body['message'] as String?,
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

  Future<Map<String, dynamic>> showTicket(int ticketId) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorSupportTicketsException();
    }

    final response = await _remote.show(token: token, ticketId: ticketId);

    if (response.statusCode == 401) {
      SessionExpiryBus.notifyExpired();
      throw const VendorSupportTicketsException();
    }

    if (!response.isSuccess) {
      throw VendorSupportTicketsException(
        response.body['message'] as String?,
        response.statusCode,
      );
    }

    final rawTicket = extractTicketPayload(response.body['data']);

    await _markSeen(ticketId, rawTicket);
    return rawTicket;
  }

  Future<Map<String, dynamic>> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorSupportTicketsException();
    }

    final attachmentPayloads = await encodeAttachmentPayloads(attachments);

    final response = await _remote.create(
      token: token,
      payload: {
        'title': title.trim(),
        'description': description.trim(),
        'category': category,
        if (attachmentPayloads.isNotEmpty) 'attachments': attachmentPayloads,
      },
    );

    if (response.statusCode == 401) {
      SessionExpiryBus.notifyExpired();
      throw const VendorSupportTicketsException();
    }

    if (!response.isSuccess) {
      throw VendorSupportTicketsException(
        response.body['message'] as String?,
        response.statusCode,
      );
    }

    final rawTicket = extractTicketPayload(response.body['data']);

    await _markSeen(asInt(rawTicket['id']), rawTicket);
    return rawTicket;
  }

  Future<Map<String, dynamic>> reply({
    required int ticketId,
    required String body,
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorSupportTicketsException();
    }

    final response = await _remote.reply(
      token: token,
      ticketId: ticketId,
      body: body,
    );

    if (response.statusCode == 401) {
      SessionExpiryBus.notifyExpired();
      throw const VendorSupportTicketsException();
    }

    if (!response.isSuccess) {
      throw VendorSupportTicketsException(
        response.body['message'] as String?,
        response.statusCode,
      );
    }

    final rawTicket = extractTicketPayload(response.body['data']);

    await _markSeen(ticketId, rawTicket);
    return rawTicket;
  }

  /// Fetches an attachment's bytes through the same authenticated transport
  /// as every other call — the download endpoint requires the vendor's
  /// bearer token, so it can't be loaded as a plain unauthenticated image
  /// URL.
  Future<List<int>> downloadAttachmentBytes(String url) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorSupportTicketsException();
    }

    try {
      return await _remote.download(token: token, url: url);
    } on VendorSupportTicketsException catch (error) {
      if (error.statusCode == 401) {
        SessionExpiryBus.notifyExpired();
      }
      rethrow;
    }
  }

  /// Records how many replies the vendor has now seen on [ticketId], so the
  /// ticket list's unread badge only counts replies added after this visit.
  Future<void> _markSeen(int ticketId, Map<String, dynamic> rawTicket) {
    return _seenStore.markSeen(ticketId, asInt(rawTicket['replies_count']));
  }

  void dispose() => _remote.dispose();
}
