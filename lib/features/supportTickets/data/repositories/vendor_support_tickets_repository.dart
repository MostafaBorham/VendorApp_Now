import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../../auth/data/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_support_tickets_exception.dart';
import '../../../suggestions_complaints/domain/models/support_ticket.dart';
import '../datasources/vendor_support_tickets_remote_data_source.dart';

class VendorSupportTicketsRepository {
  VendorSupportTicketsRepository({
    VendorSupportTicketsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
  }) : _remote =
           remoteDataSource ??
           VendorSupportTicketsRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  final VendorSupportTicketsRemoteDataSource _remote;
  final VendorSessionStore _localStorage;

  Future<List<SupportTicket>> list({bool forceRefresh = false}) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorSupportTicketsException();
    }

    final response = await _remote.list(token: token);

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
    final list = rawTickets is List
        ? rawTickets
        : rawTickets is Map<String, dynamic>
        ? rawTickets['data']
        : null;

    if (list is! List) {
      return const [];
    }

    return list
        .whereType<Map<String, dynamic>>()
        .map(SupportTicket.fromJson)
        .toList();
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

    return rawTicket;
  }

  Future<Map<String, dynamic>> createTicket({
    required String title,
    required String description,
    String category = 'other',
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

    return rawTicket;
  }

  void dispose() => _remote.dispose();
}
