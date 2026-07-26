import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

import '../contracts/vendor_products_repository.dart';
import '../../domain/models/vendor_product.dart';
import '../../domain/models/vendor_products_fetch_result.dart';
import '../../application/products_commands.dart';

class FetchVendorProductsUseCase {
  const FetchVendorProductsUseCase(this._repository);

  final VendorProductsRepositoryContract _repository;

  Future<AppResult<VendorProductsFetchResult>> call(
    FetchVendorProductsQuery query,
  ) {
    return guardAppResult(
      () => _repository.fetchAllProducts(forceRefresh: query.forceRefresh),
    );
  }
}

class SetProductAvailabilityUseCase {
  const SetProductAvailabilityUseCase(this._repository);

  final VendorProductsRepositoryContract _repository;

  Future<AppResult<VendorProduct>> call(SetProductAvailabilityCommand command) {
    return guardAppResult(
      () => _repository.setAvailability(
        slug: command.slug,
        lockVersion: command.lockVersion,
        isAvailable: command.isAvailable,
      ),
    );
  }
}
