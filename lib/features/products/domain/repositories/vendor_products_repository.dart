import '../entities/vendor_product.dart';
import '../entities/vendor_products_fetch_result.dart';

abstract interface class VendorProductsRepository {
  Future<VendorProductsFetchResult> fetchAllProducts({
    bool forceRefresh = false,
  });

  Future<VendorProduct> setAvailability({
    required String slug,
    required int lockVersion,
    required bool isAvailable,
  });
}
