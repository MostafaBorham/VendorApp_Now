import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/contracts/vendor_products_repository.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/models/vendor_product.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/models/vendor_products_fetch_result.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/usecases/products_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/controllers/products_list_controller.dart';

class _FakeVendorProductsRepository
    implements VendorProductsRepositoryContract {
  Completer<VendorProductsFetchResult>? fetchCompleter;
  Completer<VendorProduct>? setAvailabilityCompleter;

  @override
  Future<VendorProductsFetchResult> fetchAllProducts({
    bool forceRefresh = false,
  }) {
    return fetchCompleter!.future;
  }

  @override
  Future<VendorProduct> setAvailability({
    required String slug,
    required int lockVersion,
    required bool isAvailable,
  }) {
    return setAvailabilityCompleter!.future;
  }
}

VendorProduct _product({
  int id = 1,
  String slug = 'product-1',
  String status = 'published',
  int lockVersion = 1,
}) {
  return VendorProduct(
    id: id,
    slug: slug,
    lockVersion: lockVersion,
    nameTranslations: const {'en': 'First Product'},
    imageUrl: null,
    status: status,
    stock: 5,
    inStock: status == 'published',
  );
}

ProductsListController _createController(
  _FakeVendorProductsRepository repository,
) {
  return ProductsListController(
    fetchVendorProducts: FetchVendorProductsUseCase(repository),
    setProductAvailability: SetProductAvailabilityUseCase(repository),
    languageCode: 'en',
    unnamedProductLabel: 'Unnamed',
    loadErrorMessage: 'Load failed',
    partialLoadMessage: 'Partial load',
    onMessage: (_) {},
  );
}

void main() {
  test('ignores in-flight loadProducts completion after dispose', () async {
    final repository = _FakeVendorProductsRepository()
      ..fetchCompleter = Completer<VendorProductsFetchResult>();
    final controller = _createController(repository);
    var notifications = 0;
    controller.addListener(() => notifications++);

    final loadFuture = controller.loadProducts();
    expect(notifications, 1);

    controller.dispose();
    repository.fetchCompleter!.complete(
      VendorProductsFetchResult(
        products: [_product()],
        token: 'token',
        isPartial: false,
      ),
    );

    await loadFuture;
    expect(notifications, 1);
  });

  test(
    'ignores in-flight updateAvailability completion after dispose',
    () async {
      final repository = _FakeVendorProductsRepository()
        ..fetchCompleter = Completer<VendorProductsFetchResult>()
        ..setAvailabilityCompleter = Completer<VendorProduct>();
      final controller = _createController(repository);
      var notifications = 0;
      controller.addListener(() => notifications++);

      repository.fetchCompleter!.complete(
        VendorProductsFetchResult(
          products: [_product()],
          token: 'token',
          isPartial: false,
        ),
      );
      await controller.loadProducts();

      final updateFuture = controller.updateAvailability(
        controller.state.products.first,
        false,
      );
      expect(notifications, 2);

      controller.dispose();
      repository.setAvailabilityCompleter!.complete(
        _product(status: 'draft', lockVersion: 2),
      );

      final feedback = await updateFuture;
      expect(feedback.shouldReload, isFalse);
      expect(feedback.shouldShowGenericError, isFalse);
      expect(notifications, 2);
    },
  );
}
