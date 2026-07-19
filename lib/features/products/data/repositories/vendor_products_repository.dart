import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../../auth/data/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_products_exception.dart';
import '../datasources/vendor_products_remote_data_source.dart';
import '../models/vendor_product.dart';

/// The vendor's product catalogue plus the auth token used to fetch it —
/// bundled so callers that also need the token (to authenticate the product
/// images' own requests) don't have to read it from storage a second time.
typedef VendorProductsFetchResult = ({List<VendorProduct> products, String token});

/// Fetches the authenticated vendor's own product catalogue, following
/// pagination until every page has been retrieved.
///
/// A short-lived, process-wide cache sits in front of the network fetch: a
/// fresh [VendorProductsRepository] is created every time the products
/// screen is opened (it's not itself a singleton), so without a cache that
/// outlives any one instance, navigating away and back would always re-fetch
/// the whole catalogue from scratch. The cache is `static` specifically so
/// it survives that — but that also means it MUST be cleared on logout
/// ([invalidateCache], wired into `VendorAuthRepository.clearSession`),
/// otherwise a second vendor signing in on the same device/app session could
/// briefly see the first vendor's cached products.
class VendorProductsRepository {
  VendorProductsRepository({
    VendorProductsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
  }) : _remote = remoteDataSource ?? VendorProductsRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  /// Hard ceiling on how many pages [fetchAllProducts] will follow, at
  /// [VendorProductsRemoteDataSource.maxPerPage] items per page — a defensive
  /// backstop (5,000 products), not a real pagination strategy. It exists so
  /// a backend bug that never flips `has_more` to false, or a catalogue far
  /// larger than this screen is designed for, can't loop forever and exhaust
  /// memory; it stops and returns whatever was fetched so far instead.
  static const int maxPages = 50;

  /// How long a cached catalogue is served without re-fetching. Short enough
  /// that a vendor editing their catalogue elsewhere (dashboard, another
  /// device) sees the change reasonably soon just by leaving and reopening
  /// this screen; a pull-to-refresh always bypasses this regardless of age.
  static const Duration cacheTtl = Duration(minutes: 3);

  static List<VendorProduct>? _cachedProducts;
  static String? _cachedToken;
  static DateTime? _cachedAt;

  static bool get _isCacheFresh {
    final cachedAt = _cachedAt;
    return cachedAt != null && DateTime.now().difference(cachedAt) < cacheTtl;
  }

  final VendorProductsRemoteDataSource _remote;
  final VendorSessionStore _localStorage;

  /// Fetches the catalogue. Serves the cached result — no network call at
  /// all — when one exists and is still within [cacheTtl], unless
  /// [forceRefresh] is set (pull-to-refresh always passes this).
  Future<VendorProductsFetchResult> fetchAllProducts({
    bool forceRefresh = false,
  }) async {
    final cachedProducts = _cachedProducts;
    final cachedToken = _cachedToken;

    if (!forceRefresh &&
        cachedProducts != null &&
        cachedToken != null &&
        _isCacheFresh) {
      return (products: cachedProducts, token: cachedToken);
    }

    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorProductsException();
    }

    final products = <VendorProduct>[];
    var page = 1;

    while (page <= maxPages) {
      final response = await _remote.fetchProducts(token: token, page: page);

      if (response.statusCode == 401) {
        SessionExpiryBus.notifyExpired();
        throw const VendorProductsException();
      }

      if (!response.isSuccess) {
        throw VendorProductsException(
          response.body['message'] as String?,
          response.statusCode,
        );
      }

      final data = response.body['data'];
      final rawProducts = data is Map<String, dynamic> ? data['products'] : null;

      if (rawProducts is List) {
        products.addAll(
          rawProducts
              .whereType<Map<String, dynamic>>()
              .map(VendorProduct.fromJson),
        );
      }

      final pagination = data is Map<String, dynamic> ? data['pagination'] : null;
      final hasMore = pagination is Map<String, dynamic>
          ? pagination['has_more'] == true
          : false;

      if (!hasMore) {
        break;
      }

      page++;
    }

    _cachedProducts = products;
    _cachedToken = token;
    _cachedAt = DateTime.now();

    return (products: products, token: token);
  }

  /// Toggles the product's publish lifecycle between `published` and
  /// `draft` — the persisted, dashboard-visible equivalent of the products
  /// screen's "Available" / "Not Available" switch. Returns the updated
  /// product (with the fresh `lock_version` the next write must echo back).
  Future<VendorProduct> setAvailability({
    required String slug,
    required int lockVersion,
    required bool isAvailable,
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorProductsException();
    }

    final response = await _remote.setStatus(
      token: token,
      slug: slug,
      lockVersion: lockVersion,
      status: isAvailable ? 'published' : 'draft',
    );

    if (response.statusCode == 401) {
      SessionExpiryBus.notifyExpired();
      throw const VendorProductsException();
    }

    if (!response.isSuccess) {
      throw VendorProductsException(
        response.body['message'] as String?,
        response.statusCode,
      );
    }

    final data = response.body['data'];
    final rawProduct = data is Map<String, dynamic> ? data['product'] : null;

    if (rawProduct is! Map<String, dynamic>) {
      throw const VendorProductsException();
    }

    final updated = VendorProduct.fromJson(rawProduct);
    _replaceCachedProduct(updated);

    return updated;
  }

  /// Keeps a still-fresh cache accurate after a successful write, rather
  /// than either leaving it stale or discarding the whole cached catalogue
  /// over a single product's change.
  static void _replaceCachedProduct(VendorProduct updated) {
    final cached = _cachedProducts;
    if (cached == null) return;

    final index = cached.indexWhere((product) => product.slug == updated.slug);
    if (index != -1) {
      cached[index] = updated;
    }
  }

  /// Drops the cached catalogue. Must be called on logout/session-expiry —
  /// see the class doc — so it never leaks one vendor's products into a
  /// different vendor's session on the same device.
  static void invalidateCache() {
    _cachedProducts = null;
    _cachedToken = null;
    _cachedAt = null;
  }

  void dispose() => _remote.dispose();
}
