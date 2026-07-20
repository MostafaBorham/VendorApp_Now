import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../../auth/data/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_orders_exception.dart';
import '../datasources/vendor_orders_remote_data_source.dart';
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

  /// The vendor's order history: every order they rejected, plus every order
  /// a driver has confirmed picking up (on_the_way and beyond).
  Future<List<VendorOrder>> fetchOrdersLog() =>
      _fetch(statuses: const ['rejected', 'on_the_way', 'delivered']);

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
