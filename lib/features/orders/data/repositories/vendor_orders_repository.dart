import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../../auth/data/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_orders_exception.dart';
import '../datasources/vendor_orders_remote_data_source.dart';
import '../models/order_timeline_entry.dart';
import '../models/vendor_order.dart';

class VendorOrdersPage {
  const VendorOrdersPage({required this.orders, required this.hasMore});

  final List<VendorOrder> orders;

  final bool hasMore;
}

class VendorOrdersRepository {
  VendorOrdersRepository({
    VendorOrdersRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
  }) : _remote =
           remoteDataSource ?? VendorOrdersRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  static const int maxPages = 20;

  final VendorOrdersRemoteDataSource _remote;
  final VendorSessionStore _localStorage;

  Future<List<VendorOrder>> fetchPendingOrders() => _fetch(status: 'pending');

  Future<List<VendorOrder>> fetchInProgressOrders() =>
      _fetch(statuses: const ['accepted', 'preparing', 'ready']);

  static const List<String> logStatuses = [
    'rejected',
    'cancelled',
    'on_the_way',
    'delivered',
  ];

  Future<VendorOrdersPage> fetchOrdersLogPage({required int page}) =>
      _fetchPage(statuses: logStatuses, page: page);

  Future<List<VendorOrder>> _fetch({
    String? status,
    List<String>? statuses,
  }) async {
    final orders = <VendorOrder>[];
    var page = 1;

    while (page <= maxPages) {
      final result = await _fetchPage(
        status: status,
        statuses: statuses,
        page: page,
      );
      orders.addAll(result.orders);

      if (!result.hasMore) break;
      page++;
    }

    return orders;
  }

  Future<VendorOrdersPage> _fetchPage({
    String? status,
    List<String>? statuses,
    required int page,
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorOrdersException();
    }

    final response = await _remote.fetchOrders(
      token: token,
      status: status,
      statuses: statuses,
      page: page,
    );

    if (response.statusCode == 401) {
      SessionExpiryBus.notifyExpired();
      throw const VendorOrdersException();
    }

    if (!response.isSuccess) {
      throw VendorOrdersException(
        response.body['message'] as String?,
        response.statusCode,
      );
    }

    final data = response.body['data'];
    final rawOrders = data is Map<String, dynamic> ? data['orders'] : null;
    final orders = rawOrders is List
        ? rawOrders
              .whereType<Map<String, dynamic>>()
              .map(VendorOrder.fromJson)
              .toList()
        : <VendorOrder>[];

    final pagination = data is Map<String, dynamic> ? data['pagination'] : null;
    final currentPage = pagination is Map<String, dynamic>
        ? _toInt(pagination['current_page'], fallback: page)
        : page;
    final lastPage = pagination is Map<String, dynamic>
        ? _toInt(pagination['last_page'], fallback: page)
        : page;

    return VendorOrdersPage(orders: orders, hasMore: currentPage < lastPage);
  }

  Future<VendorOrder?> fetchOrder(String uuid) async {
    try {
      final token = await _localStorage.getClientToken();
      if (token == null || token.isEmpty) return null;

      final response = await _remote.fetchOrder(token: token, uuid: uuid);
      if (!response.isSuccess) return null;

      final data = response.body['data'];
      final rawOrder = data is Map<String, dynamic> ? data['order'] : null;

      return rawOrder is Map<String, dynamic>
          ? VendorOrder.fromJson(rawOrder)
          : null;
    } catch (_) {
      return null;
    }
  }

  Future<List<OrderTimelineEntry>> fetchTimeline(String uuid) async {
    try {
      final token = await _localStorage.getClientToken();
      if (token == null || token.isEmpty) return const [];

      final response = await _remote.fetchTimeline(token: token, uuid: uuid);
      if (!response.isSuccess) return const [];

      final data = response.body['data'];
      final rawTimeline = data is Map<String, dynamic>
          ? data['timeline']
          : null;

      return rawTimeline is List
          ? rawTimeline
                .whereType<Map<String, dynamic>>()
                .map(OrderTimelineEntry.fromJson)
                .toList()
          : const [];
    } catch (_) {
      return const [];
    }
  }

  Future<void> acceptOrder(String uuid) => _updateStatus(uuid, 'accepted');

  Future<void> rejectOrder(String uuid, String? reason) =>
      _updateStatus(uuid, 'rejected', reason: reason);

  /// Marks an accepted/preparing order as ready for a delivery man to pick up.
  Future<void> markReady(String uuid) => _updateStatus(uuid, 'ready');

  Future<void> _updateStatus(
    String uuid,
    String status, {
    String? reason,
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorOrdersException();
    }

    final response = await _remote.updateStatus(
      token: token,
      uuid: uuid,
      status: status,
      reason: reason,
    );

    if (response.statusCode == 401) {
      SessionExpiryBus.notifyExpired();
      throw const VendorOrdersException();
    }

    if (!response.isSuccess) {
      throw VendorOrdersException(
        response.body['message'] as String?,
        response.statusCode,
      );
    }
  }

  void dispose() => _remote.dispose();
}

int _toInt(Object? raw, {required int fallback}) {
  if (raw is int) return raw;
  return int.tryParse('$raw') ?? fallback;
}
