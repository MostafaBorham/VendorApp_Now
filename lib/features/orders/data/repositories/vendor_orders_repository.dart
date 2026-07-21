import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../../auth/data/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_orders_exception.dart';
import '../datasources/vendor_orders_remote_data_source.dart';
import '../models/order_timeline_entry.dart';
import '../models/vendor_order.dart';

/// Fetches the authenticated vendor's own orders and drives their
/// Accept/Reject lifecycle.
///
/// Unlike the product catalogue, this list must always reflect the current
/// backend state (new orders can arrive at any time and are time-sensitive),
/// so — deliberately, unlike `VendorProductsRepository` — no cache sits in
/// front of the fetch.
class VendorOrdersRepository {
  VendorOrdersRepository({
    VendorOrdersRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
  }) : _remote = remoteDataSource ?? VendorOrdersRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  /// Defensive backstop on pagination, mirroring
  /// `VendorProductsRepository.maxPages` — not a real pagination strategy.
  static const int maxPages = 20;

  final VendorOrdersRemoteDataSource _remote;
  final VendorSessionStore _localStorage;

  /// New orders still awaiting the vendor's Accept/Reject decision.
  Future<List<VendorOrder>> fetchPendingOrders() => _fetch(status: 'pending');

  /// Orders the vendor accepted and is preparing, up to and including being
  /// marked ready — waiting on a delivery man to pick them up.
  Future<List<VendorOrder>> fetchInProgressOrders() =>
      _fetch(statuses: const ['accepted', 'preparing', 'ready']);

  /// The vendor's order history: every order they rejected, every order the
  /// customer cancelled, plus every order a driver has confirmed picking up
  /// (on_the_way and beyond).
  Future<List<VendorOrder>> fetchOrdersLog() =>
      _fetch(statuses: const ['rejected', 'cancelled', 'on_the_way', 'delivered']);

  Future<List<VendorOrder>> _fetch({String? status, List<String>? statuses}) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorOrdersException();
    }

    final orders = <VendorOrder>[];
    var page = 1;

    while (page <= maxPages) {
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

      if (rawOrders is List) {
        orders.addAll(
          rawOrders.whereType<Map<String, dynamic>>().map(VendorOrder.fromJson),
        );
      }

      final pagination = data is Map<String, dynamic> ? data['pagination'] : null;
      // Falls back to the loop's own `page`, not a fixed value, so a
      // malformed/missing pagination block can't be misread as "done" — it
      // instead falls through to the `maxPages` backstop below.
      final currentPage = pagination is Map<String, dynamic>
          ? _toInt(pagination['current_page'], fallback: page)
          : page;
      final lastPage = pagination is Map<String, dynamic>
          ? _toInt(pagination['last_page'], fallback: page)
          : page;

      if (currentPage >= lastPage) {
        break;
      }

      page++;
    }

    return orders;
  }

  /// Re-checks a single order's current status — used after its confirmation
  /// countdown expires, to detect a server-side auto-rejection without
  /// reloading the whole list. Returns null on any failure (network hiccup,
  /// missing token, non-success response) so a caller polling this in the
  /// background can simply retry on its next tick rather than surface an
  /// error the vendor never asked to see.
  Future<VendorOrder?> fetchOrder(String uuid) async {
    try {
      final token = await _localStorage.getClientToken();
      if (token == null || token.isEmpty) return null;

      final response = await _remote.fetchOrder(token: token, uuid: uuid);
      if (!response.isSuccess) return null;

      final data = response.body['data'];
      final rawOrder = data is Map<String, dynamic> ? data['order'] : null;

      return rawOrder is Map<String, dynamic> ? VendorOrder.fromJson(rawOrder) : null;
    } catch (_) {
      return null;
    }
  }

  /// The order's status-change history, for the order-details screen's
  /// tracking timeline. Returns an empty list on any failure — a missing
  /// timeline is a degraded detail view, not something worth interrupting the
  /// vendor with an error for.
  Future<List<OrderTimelineEntry>> fetchTimeline(String uuid) async {
    try {
      final token = await _localStorage.getClientToken();
      if (token == null || token.isEmpty) return const [];

      final response = await _remote.fetchTimeline(token: token, uuid: uuid);
      if (!response.isSuccess) return const [];

      final data = response.body['data'];
      final rawTimeline = data is Map<String, dynamic> ? data['timeline'] : null;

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

  Future<void> _updateStatus(String uuid, String status, {String? reason}) async {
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
