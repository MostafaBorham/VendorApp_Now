import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/core/session/session_expiry_handler.dart';
import 'package:nowdelivery_vendor_app/core/session/vendor_session_guard.dart';

import '../../../auth/domain/repositories/vendor_session_store.dart';
import '../../domain/repositories/vendor_products_repository.dart';
import '../../domain/exceptions/vendor_products_exception.dart';
import '../../domain/entities/vendor_products_fetch_result.dart';
import '../../domain/entities/vendor_product.dart';
import '../datasources/vendor_products_remote_data_source.dart';
import '../mappers/vendor_product_payload_mapper.dart';

class VendorProductsRepositoryImpl implements VendorProductsRepository {
  VendorProductsRepositoryImpl({
    VendorProductsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
    this._onSessionExpired,
  }) : _remote =
           remoteDataSource ?? VendorProductsRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  static const int maxPages = 50;

  static const Duration cacheTtl = Duration(minutes: 3);

  static List<VendorProduct>? _cachedProducts;
  static String? _cachedToken;
  static DateTime? _cachedAt;
  static Timer? _cacheExpiryTimer;
  static Duration _effectiveCacheTtl = cacheTtl;

  static bool get _isCacheFresh {
    final cachedAt = _cachedAt;
    return cachedAt != null &&
        DateTime.now().difference(cachedAt) < _effectiveCacheTtl;
  }

  final VendorProductsRemoteDataSource _remote;
  final VendorSessionStore _localStorage;
  final SessionExpiryHandler? _onSessionExpired;
  VendorSessionGuard get _sessionGuard => VendorSessionGuard(
    sessionStore: _localStorage,
    onSessionExpired: _onSessionExpired,
  );

  @override
  Future<VendorProductsFetchResult> fetchAllProducts({
    bool forceRefresh = false,
  }) async {
    final token = await _sessionGuard.requireToken(
      const VendorProductsException(),
    );

    final cachedProducts = _cachedProducts;

    if (!forceRefresh &&
        cachedProducts != null &&
        _cachedToken == token &&
        _isCacheFresh) {
      return VendorProductsFetchResult(
        products: cachedProducts,
        token: token,
        isPartial: false,
      );
    }

    final products = <VendorProduct>[];
    var page = 1;
    var isPartial = false;

    while (page <= maxPages) {
      try {
        final response = await _remote.fetchProducts(token: token, page: page);

        if (response.statusCode == 401) {
          await _sessionGuard.notifySessionExpired();
          if (products.isEmpty) {
            throw const VendorProductsException(null, 401);
          }
          isPartial = true;
          break;
        }

        if (!response.isSuccess) {
          if (products.isEmpty) {
            throw VendorProductsException(
              VendorApiTransport.safeStringField(response.body, 'message'),
              response.statusCode,
            );
          }
          isPartial = true;
          break;
        }

        final data = response.body['data'];
        final rawProducts = data is Map<String, dynamic>
            ? data['products']
            : null;

        if (rawProducts is List) {
          products.addAll(
            rawProducts.whereType<Map<String, dynamic>>().map(
              VendorProductPayloadMapper.fromMap,
            ),
          );
        }

        final pagination = data is Map<String, dynamic>
            ? data['pagination']
            : null;

        if (pagination is! Map<String, dynamic>) {
          // A completely absent pagination block on the very first page is
          // a plausible "single unwrapped page" response shape, not an
          // error. Any other page missing it is an unexpected schema drift
          // that used to silently stop paging with zero signal.
          if (page > 1) {
            CrashReporter.recordError(
              StateError(
                'Unexpected/missing "pagination" on page $page of vendor '
                'products response',
              ),
              StackTrace.current,
              reason: 'VendorProductsRepositoryImpl.fetchAllProducts',
            );
            isPartial = true;
          }
          break;
        }

        if (pagination['has_more'] != true) break;

        page++;
      } on VendorProductsException {
        rethrow;
      } catch (error, stack) {
        if (products.isEmpty) rethrow;
        CrashReporter.recordError(
          error,
          stack,
          reason:
              'VendorProductsRepositoryImpl.fetchAllProducts: page $page failed '
              'after $page prior page(s) already succeeded',
        );
        isPartial = true;
        break;
      }
    }

    if (page > maxPages && !isPartial) {
      CrashReporter.recordError(
        StateError('Vendor product catalog truncated at $maxPages pages'),
        StackTrace.current,
        reason: 'VendorProductsRepositoryImpl.fetchAllProducts',
      );
      isPartial = true;
    }

    // Partial results are never cached as if they were the complete,
    // fresh catalog — the next fetch should retry for completeness rather
    // than treat a truncated list as authoritative for `cacheTtl`.
    if (!isPartial) {
      _storeCache(products, token);
    }

    return VendorProductsFetchResult(
      products: products,
      token: token,
      isPartial: isPartial,
    );
  }

  @override
  Future<VendorProduct> setAvailability({
    required String slug,
    required int lockVersion,
    required bool isAvailable,
  }) async {
    final token = await _sessionGuard.requireToken(
      const VendorProductsException(),
    );

    final response = await _remote.setStatus(
      token: token,
      slug: slug,
      lockVersion: lockVersion,
      status: isAvailable ? 'published' : 'draft',
    );

    if (response.statusCode == 401) {
      await _sessionGuard.notifySessionExpired();
      throw const VendorProductsException(null, 401);
    }

    if (!response.isSuccess) {
      throw VendorProductsException(
        VendorApiTransport.safeStringField(response.body, 'message'),
        response.statusCode,
      );
    }

    final data = response.body['data'];
    final rawProduct = data is Map<String, dynamic> ? data['product'] : null;

    if (rawProduct is! Map<String, dynamic>) {
      throw const VendorProductsException();
    }

    final updated = VendorProductPayloadMapper.fromMap(rawProduct);
    _replaceCachedProduct(updated);

    return updated;
  }

  static void _replaceCachedProduct(VendorProduct updated) {
    final cached = _cachedProducts;
    if (cached == null) return;

    final index = cached.indexWhere((product) => product.slug == updated.slug);
    if (index != -1) {
      cached[index] = updated;
    }
  }

  static void _storeCache(List<VendorProduct> products, String token) {
    _cachedProducts = products;
    _cachedToken = token;
    _cachedAt = DateTime.now();
    _scheduleCacheEviction();
  }

  static void _scheduleCacheEviction() {
    _cacheExpiryTimer?.cancel();
    if (_cachedProducts == null) {
      _cacheExpiryTimer = null;
      return;
    }

    if (_effectiveCacheTtl <= Duration.zero) {
      invalidateCache();
      return;
    }

    _cacheExpiryTimer = Timer(_effectiveCacheTtl, invalidateCache);
  }

  static void invalidateCache() {
    _cacheExpiryTimer?.cancel();
    _cacheExpiryTimer = null;
    _cachedProducts = null;
    _cachedToken = null;
    _cachedAt = null;
  }

  @visibleForTesting
  static void debugSetCacheTtl(Duration ttl) {
    _effectiveCacheTtl = ttl;
    if (_cachedProducts != null) {
      _scheduleCacheEviction();
    }
  }

  @visibleForTesting
  static void debugResetCacheTtl() {
    debugSetCacheTtl(cacheTtl);
  }

  void dispose() => _remote.dispose();
}
