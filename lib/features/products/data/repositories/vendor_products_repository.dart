import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../../auth/data/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_products_exception.dart';
import '../datasources/vendor_products_remote_data_source.dart';
import '../models/vendor_product.dart';

typedef VendorProductsFetchResult = ({
  List<VendorProduct> products,
  String token,
});

class VendorProductsRepository {
  VendorProductsRepository({
    VendorProductsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
  }) : _remote =
           remoteDataSource ?? VendorProductsRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  static const int maxPages = 50;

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
      final rawProducts = data is Map<String, dynamic>
          ? data['products']
          : null;

      if (rawProducts is List) {
        products.addAll(
          rawProducts.whereType<Map<String, dynamic>>().map(
            VendorProduct.fromJson,
          ),
        );
      }

      final pagination = data is Map<String, dynamic>
          ? data['pagination']
          : null;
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

  static void _replaceCachedProduct(VendorProduct updated) {
    final cached = _cachedProducts;
    if (cached == null) return;

    final index = cached.indexWhere((product) => product.slug == updated.slug);
    if (index != -1) {
      cached[index] = updated;
    }
  }

  static void invalidateCache() {
    _cachedProducts = null;
    _cachedToken = null;
    _cachedAt = null;
  }

  void dispose() => _remote.dispose();
}
