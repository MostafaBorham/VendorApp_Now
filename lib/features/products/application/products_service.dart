import '../domain/contracts/vendor_products_repository.dart';
import '../domain/models/vendor_product.dart';
import '../domain/models/vendor_products_fetch_result.dart';

class ProductsService {
  const ProductsService(this._repository);

  final VendorProductsRepositoryContract _repository;

  Future<VendorProductsFetchResult> fetchAllProducts({
    bool forceRefresh = false,
  }) {
    return _repository.fetchAllProducts(forceRefresh: forceRefresh);
  }

  Future<VendorProduct> setAvailability({
    required String slug,
    required int lockVersion,
    required bool isAvailable,
  }) {
    return _repository.setAvailability(
      slug: slug,
      lockVersion: lockVersion,
      isAvailable: isAvailable,
    );
  }
}
