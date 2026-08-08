import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/entities/vendor_product.dart';

class ProductListItemVm {
  const ProductListItemVm({
    required this.id,
    required this.slug,
    required this.name,
    required this.imageUrl,
    required this.product,
    this.isUpdating = false,
  });

  final int id;
  final String slug;
  final String name;
  final String? imageUrl;
  final VendorProduct product;
  final bool isUpdating;

  bool get isAvailable => product.isAvailable;

  ProductListItemVm copyWith({
    String? name,
    String? imageUrl,
    VendorProduct? product,
    bool? isUpdating,
  }) {
    return ProductListItemVm(
      id: id,
      slug: slug,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      product: product ?? this.product,
      isUpdating: isUpdating ?? this.isUpdating,
    );
  }
}

class ProductListItemNotifier extends ValueNotifier<ProductListItemVm> {
  ProductListItemNotifier(super.value);

  void replace(ProductListItemVm next) {
    if (identical(value, next)) {
      return;
    }
    value = next;
  }
}

class ProductsListState {
  const ProductsListState({
    required this.products,
    this.authToken,
    this.isLoading = true,
    this.hasError = false,
  });

  final List<ProductListItemVm> products;
  final String? authToken;
  final bool isLoading;
  final bool hasError;

  factory ProductsListState.initial() => const ProductsListState(products: []);

  ProductsListState copyWith({
    List<ProductListItemVm>? products,
    String? authToken,
    bool clearAuthToken = false,
    bool? isLoading,
    bool? hasError,
  }) {
    return ProductsListState(
      products: products ?? this.products,
      authToken: clearAuthToken ? null : authToken ?? this.authToken,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
    );
  }
}
