import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/core/session/session_expiry_handler.dart';
import 'package:nowdelivery_vendor_app/core/session/vendor_session_guard.dart';

import '../../../auth/domain/repositories/vendor_session_store.dart';
import '../../domain/repositories/vendor_orders_repository.dart';
import '../../domain/exceptions/vendor_orders_exception.dart';
import '../../domain/entities/order_timeline_entry.dart';
import '../../domain/entities/vendor_order.dart';
import '../../domain/entities/vendor_orders_page.dart';
import '../datasources/vendor_orders_remote_data_source.dart';
import '../mappers/order_timeline_mapper.dart';
import '../mappers/vendor_order_mapper.dart';

class VendorOrdersRepositoryImpl implements VendorOrdersRepository {
  VendorOrdersRepositoryImpl({
    VendorOrdersRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
    this._onSessionExpired,
  }) : _remote =
           remoteDataSource ?? VendorOrdersRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  static const int maxPages = 20;

  final VendorOrdersRemoteDataSource _remote;
  final VendorSessionStore _localStorage;
  final SessionExpiryHandler? _onSessionExpired;
  VendorSessionGuard get _sessionGuard => VendorSessionGuard(
    sessionStore: _localStorage,
    onSessionExpired: _onSessionExpired,
  );

  @override
  Future<List<VendorOrder>> fetchPendingOrders() => _fetch(status: 'pending');

  static const List<String> inProgressStatuses = [
    'accepted',
    'preparing',
    'ready',
  ];

  @override
  Future<List<VendorOrder>> fetchInProgressOrders() =>
      _fetch(statuses: inProgressStatuses);

  @override
  Future<VendorOrdersPage> fetchInProgressOrdersPage({
    required int page,
    int? perPage,
  }) => _fetchPage(statuses: inProgressStatuses, page: page, perPage: perPage);

  static const List<String> logStatuses = [
    'rejected',
    'cancelled',
    'on_the_way',
    'delivered',
  ];

  @override
  Future<VendorOrdersPage> fetchOrdersLogPage({required int page}) =>
      _fetchPage(statuses: logStatuses, page: page);

  Future<List<VendorOrder>> _fetch({
    String? status,
    List<String>? statuses,
  }) async {
    // Fetch the first page to learn how many pages the feed has, then fan the
    // rest out concurrently instead of walking them one blocking round-trip at
    // a time. This keeps the load time close to a single request even when the
    // feed spans several pages.
    final first = await _fetchPage(status: status, statuses: statuses, page: 1);

    final lastPage = first.lastPage ?? 1;
    if (lastPage <= 1) {
      return first.orders;
    }

    // Cap a misbehaving backend that reports an unbounded page count.
    final effectiveLastPage = lastPage > maxPages ? maxPages : lastPage;
    final remaining = await Future.wait([
      for (var page = 2; page <= effectiveLastPage; page++)
        _fetchPage(status: status, statuses: statuses, page: page),
    ]);

    return <VendorOrder>[
      ...first.orders,
      for (final page in remaining) ...page.orders,
    ];
  }

  Future<VendorOrdersPage> _fetchPage({
    String? status,
    List<String>? statuses,
    required int page,
    int? perPage,
  }) async {
    final token = await _sessionGuard.requireToken(
      const VendorOrdersException(),
    );

    final response = await _remote.fetchOrders(
      token: token,
      status: status,
      statuses: statuses,
      page: page,
      perPage: perPage ?? VendorOrdersRemoteDataSource.maxPerPage,
    );

    if (response.statusCode == 401) {
      await _sessionGuard.notifySessionExpired();
      throw const VendorOrdersException();
    }

    if (!response.isSuccess) {
      throw VendorOrdersException(
        VendorApiTransport.safeStringField(response.body, 'message'),
        response.statusCode,
      );
    }

    final data = response.body['data'];
    final rawOrders = data is Map<String, dynamic> ? data['orders'] : null;
    final orders = rawOrders is List
        ? rawOrders
              .whereType<Map<String, dynamic>>()
              .map(VendorOrderMapper.fromMap)
              .toList()
        : <VendorOrder>[];

    final pagination = data is Map<String, dynamic> ? data['pagination'] : null;
    final currentPage = pagination is Map<String, dynamic>
        ? coerceInt(pagination['current_page'], fallback: page)
        : page;
    final lastPage = pagination is Map<String, dynamic>
        ? coerceInt(pagination['last_page'], fallback: page)
        : page;
    // Only surface a total when the backend actually reports one; otherwise
    // leave it null so callers fall back to the accumulated loaded count rather
    // than mistaking a single page's size for the grand total.
    final total = pagination is Map<String, dynamic> && pagination['total'] != null
        ? coerceInt(pagination['total'], fallback: orders.length)
        : null;

    return VendorOrdersPage(
      orders: orders,
      hasMore: currentPage < lastPage,
      lastPage: lastPage,
      total: total,
    );
  }

  @override
  Future<VendorOrder?> fetchOrder(String uuid) async {
    final token = await _sessionGuard.requireToken(
      const VendorOrdersException(),
    );

    try {
      final response = await _remote.fetchOrder(token: token, uuid: uuid);

      if (response.statusCode == 401) {
        await _sessionGuard.notifySessionExpired();
        throw const VendorOrdersException();
      }

      if (!response.isSuccess) {
        throw VendorOrdersException(
          VendorApiTransport.safeStringField(response.body, 'message'),
          response.statusCode,
        );
      }

      final data = _requireResponseDataMap(
        response.body,
        message: 'Invalid order response.',
      );
      final rawOrder = _requireResponseMap(
        data['order'],
        message: 'Invalid order response.',
      );

      return VendorOrderMapper.fromMap(rawOrder);
    } on VendorOrdersException {
      rethrow;
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'VendorOrdersRepositoryImpl.fetchOrder',
      );
      throw const VendorOrdersException('Invalid order response.', 500);
    }
  }

  @override
  Future<List<OrderTimelineEntry>> fetchTimeline(String uuid) async {
    final token = await _sessionGuard.requireToken(
      const VendorOrdersException(),
    );

    try {
      final response = await _remote.fetchTimeline(token: token, uuid: uuid);

      if (response.statusCode == 401) {
        await _sessionGuard.notifySessionExpired();
        throw const VendorOrdersException();
      }

      if (!response.isSuccess) {
        throw VendorOrdersException(
          VendorApiTransport.safeStringField(response.body, 'message'),
          response.statusCode,
        );
      }

      final data = _requireResponseDataMap(
        response.body,
        message: 'Invalid order timeline response.',
      );
      final rawTimeline = data['timeline'];
      if (rawTimeline is! List) {
        throw const VendorOrdersException(
          'Invalid order timeline response.',
          500,
        );
      }

      return rawTimeline
          .map<Map<String, dynamic>>((entry) {
            if (entry is! Map<String, dynamic>) {
              throw const VendorOrdersException(
                'Invalid order timeline response.',
                500,
              );
            }
            return entry;
          })
          .map(OrderTimelineMapper.fromMap)
          .toList();
    } on VendorOrdersException {
      rethrow;
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'VendorOrdersRepositoryImpl.fetchTimeline',
      );
      throw const VendorOrdersException(
        'Invalid order timeline response.',
        500,
      );
    }
  }

  /// Accepting a new order moves it straight into preparation, so the backend
  /// status jumps from `pending` to `preparing` and the order lands in the
  /// in-preparation tab ready for the vendor to mark it ready for delivery.
  @override
  Future<void> acceptOrder(String uuid) => _updateStatus(uuid, 'preparing');

  @override
  Future<void> rejectOrder(String uuid, String? reason) =>
      _updateStatus(uuid, 'rejected', reason: reason);

  /// Marks an accepted/preparing order as ready for a delivery man to pick up.
  @override
  Future<void> markReady(String uuid) => _updateStatus(uuid, 'ready');

  /// Marks an accepted order as being prepared by the vendor.
  @override
  Future<void> markPreparing(String uuid) => _updateStatus(uuid, 'preparing');

  Future<void> _updateStatus(
    String uuid,
    String status, {
    String? reason,
  }) async {
    final token = await _sessionGuard.requireToken(
      const VendorOrdersException(),
    );

    final response = await _remote.updateStatus(
      token: token,
      uuid: uuid,
      status: status,
      reason: reason,
    );

    if (response.statusCode == 401) {
      await _sessionGuard.notifySessionExpired();
      throw const VendorOrdersException();
    }

    if (!response.isSuccess) {
      throw VendorOrdersException(
        VendorApiTransport.safeStringField(response.body, 'message'),
        response.statusCode,
      );
    }
  }

  void dispose() => _remote.dispose();
}

Map<String, dynamic> _requireResponseDataMap(
  Map<String, dynamic> body, {
  required String message,
}) {
  final data = body['data'];
  if (data is! Map<String, dynamic>) {
    throw VendorOrdersException(message, 500);
  }
  return data;
}

Map<String, dynamic> _requireResponseMap(
  Object? value, {
  required String message,
}) {
  if (value is! Map<String, dynamic>) {
    throw VendorOrdersException(message, 500);
  }
  return value;
}
