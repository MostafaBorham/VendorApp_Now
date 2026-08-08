import '../models/vendor_product.dart';
import '../models/vendor_products_fetch_result.dart';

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
