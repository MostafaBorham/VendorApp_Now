import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../../auth/data/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_support_tickets_exception.dart';
import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_tickets_page.dart';
import '../datasources/vendor_support_tickets_remote_data_source.dart';
import '../local/support_ticket_seen_store.dart';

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

    final data = response.body['data'];
    final rawTickets = data is Map<String, dynamic> ? data['tickets'] : null;
    final rawList = rawTickets is List
        ? rawTickets
        : rawTickets is Map<String, dynamic>
        ? rawTickets['data']
        : null;

    final tickets = rawList is List
        ? rawList
              .whereType<Map<String, dynamic>>()
              .map(SupportTicket.fromJson)
              .toList()
        : const <SupportTicket>[];

    final meta = data is Map<String, dynamic> ? data['meta'] : null;
    final hasMore = meta is Map<String, dynamic>
        ? _asInt(meta['current_page']) < _asInt(meta['last_page'])
        : false;

    final seenCounts = await _seenStore.lastSeenRepliesCounts(
      tickets.map((ticket) => ticket.id),
    );
    final decorated = tickets
        .map(
          (ticket) => ticket.copyWith(
            unreadCount: (ticket.repliesCount - (seenCounts[ticket.id] ?? 0))
                .clamp(0, ticket.repliesCount),
          ),
        )
        .toList();

    return SupportTicketsPage(tickets: decorated, hasMore: hasMore);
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

    final data = response.body['data'];
    final rawTicket = data is Map<String, dynamic> ? data['ticket'] : null;
    if (rawTicket is! Map<String, dynamic>) {
      throw const VendorSupportTicketsException();
    }

    await _markSeen(ticketId, rawTicket);
    return rawTicket;
  }

  Future<Map<String, dynamic>> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<Map<String, String>> attachments = const [],
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorSupportTicketsException();
    }

    final response = await _remote.create(
      token: token,
      payload: {
        'title': title.trim(),
        'description': description.trim(),
        'category': category,
        if (attachments.isNotEmpty) 'attachments': attachments,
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

    final data = response.body['data'];
    final rawTicket = data is Map<String, dynamic> ? data['ticket'] : null;
    if (rawTicket is! Map<String, dynamic>) {
      throw const VendorSupportTicketsException();
    }

    await _markSeen(_asInt(rawTicket['id']), rawTicket);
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

    final data = response.body['data'];
    final rawTicket = data is Map<String, dynamic> ? data['ticket'] : null;
    if (rawTicket is! Map<String, dynamic>) {
      throw const VendorSupportTicketsException();
    }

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
    return _seenStore.markSeen(ticketId, _asInt(rawTicket['replies_count']));
  }

  void dispose() => _remote.dispose();
}

int _asInt(Object? value) {
  if (value is int) return value;
  return int.tryParse('$value') ?? 0;
}
