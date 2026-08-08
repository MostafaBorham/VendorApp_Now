import 'package:nowdelivery_vendor_app/core/result/app_result.dart';

import '../repositories/vendor_products_repository.dart';
import '../../domain/entities/vendor_product.dart';
import '../../domain/entities/vendor_products_fetch_result.dart';
import 'products_commands.dart';

class FetchVendorProductsUseCase {
  const FetchVendorProductsUseCase(this._repository);

  final VendorProductsRepository _repository;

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

  final VendorProductsRepository _repository;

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
