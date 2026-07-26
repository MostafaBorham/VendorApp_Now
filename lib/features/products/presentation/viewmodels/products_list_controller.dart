import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/features/products/application/products_commands.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/models/vendor_product.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/usecases/products_use_cases.dart';

import 'products_list_state.dart';

class ProductsListController extends ChangeNotifier {
  ProductsListController({
    required FetchVendorProductsUseCase fetchVendorProducts,
    required SetProductAvailabilityUseCase setProductAvailability,
    required String languageCode,
    required String unnamedProductLabel,
    required String loadErrorMessage,
    required String partialLoadMessage,
    required ValueChanged<String> onMessage,
  }) : _fetchVendorProducts = fetchVendorProducts,
       _setProductAvailability = setProductAvailability,
       _languageCode = languageCode,
       _unnamedProductLabel = unnamedProductLabel,
       _loadErrorMessage = loadErrorMessage,
       _partialLoadMessage = partialLoadMessage,
       _onMessage = onMessage;

  final FetchVendorProductsUseCase _fetchVendorProducts;
  final SetProductAvailabilityUseCase _setProductAvailability;
  final ValueChanged<String> _onMessage;

  ProductsListState _state = ProductsListState.initial();
  ProductsListState get state => _state;

  int _fetchGeneration = 0;
  String _languageCode;
  String _unnamedProductLabel;
  String _loadErrorMessage;
  String _partialLoadMessage;

  void updateLocalization({
    required String languageCode,
    required String unnamedProductLabel,
    required String loadErrorMessage,
    required String partialLoadMessage,
  }) {
    final localizationChanged =
        _languageCode != languageCode ||
        _unnamedProductLabel != unnamedProductLabel ||
        _loadErrorMessage != loadErrorMessage ||
        _partialLoadMessage != partialLoadMessage;
    if (!localizationChanged) {
      return;
    }

    _languageCode = languageCode;
    _unnamedProductLabel = unnamedProductLabel;
    _loadErrorMessage = loadErrorMessage;
    _partialLoadMessage = partialLoadMessage;
    if (_state.products.isEmpty) {
      return;
    }

    _emit(
      _state.copyWith(
        products: _state.products
            .map(
              (product) =>
                  _mapProduct(product.product, isUpdating: product.isUpdating),
            )
            .toList(),
      ),
    );
  }

  Future<void> loadProducts({bool forceRefresh = false}) async {
    final isInitialLoad = _state.products.isEmpty;
    final generation = ++_fetchGeneration;

    if (isInitialLoad) {
      _emit(_state.copyWith(isLoading: true, hasError: false));
    }

    try {
      final result = await _fetchVendorProducts(
        FetchVendorProductsQuery(forceRefresh: forceRefresh),
      );
      final data = result.dataOrNull;
      final failure = result.failureOrNull;
      if (data == null) {
        if (generation != _fetchGeneration) {
          return;
        }
        if (isInitialLoad) {
          _emit(_state.copyWith(isLoading: false, hasError: true));
        } else {
          _onMessage(
            failure?.message?.trim().isNotEmpty == true
                ? failure!.message!
                : _loadErrorMessage,
          );
        }
        return;
      }

      if (generation != _fetchGeneration) {
        return;
      }

      _emit(
        _state.copyWith(
          authToken: data.token,
          products: data.products
              .map((product) => _mapProduct(product))
              .toList(),
          isLoading: false,
          hasError: false,
        ),
      );

      if (data.isPartial) {
        _onMessage(_partialLoadMessage);
      }
    } catch (error, stack) {
      if (generation != _fetchGeneration) {
        return;
      }

      if (isInitialLoad) {
        _emit(_state.copyWith(isLoading: false, hasError: true));
      } else {
        CrashReporter.recordError(
          error,
          stack,
          reason: 'ProductsListController.loadProducts',
        );
        _onMessage(_loadErrorMessage);
      }
    }
  }

  Future<ProductAvailabilityFeedback> updateAvailability(
    ProductListItemVm item,
    bool value,
  ) async {
    if (item.isUpdating) {
      return const ProductAvailabilityFeedback.noop();
    }

    if (item.slug.isEmpty) {
      return const ProductAvailabilityFeedback.message();
    }

    if (value && item.product.stock <= 0) {
      return const ProductAvailabilityFeedback.message();
    }

    final previous = item.product;
    _replaceItem(
      item.slug,
      item.copyWith(
        isUpdating: true,
        product: previous.copyWith(status: value ? 'published' : 'draft'),
      ),
    );

    try {
      final result = await _setProductAvailability(
        SetProductAvailabilityCommand(
          slug: previous.slug,
          lockVersion: previous.lockVersion,
          isAvailable: value,
        ),
      );
      final updated = result.dataOrNull;
      final failure = result.failureOrNull;
      if (updated == null) {
        _replaceItem(
          item.slug,
          item.copyWith(product: previous, isUpdating: false),
        );
        return ProductAvailabilityFeedback(
          shouldReload: failure?.isConflictFailure == true,
          shouldShowConflictMessage: failure?.isConflictFailure == true,
          shouldShowGenericError: failure?.isConflictFailure != true,
          customMessage: failure?.message,
        );
      }

      _replaceItem(item.slug, _mapProduct(updated, isUpdating: false));
      return const ProductAvailabilityFeedback.noop();
    } on AppFailure catch (error) {
      _replaceItem(
        item.slug,
        item.copyWith(product: previous, isUpdating: false),
      );
      return ProductAvailabilityFeedback(
        shouldReload: error.isConflictFailure,
        shouldShowConflictMessage: error.isConflictFailure,
        shouldShowGenericError: !error.isConflictFailure,
      );
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'ProductsListController.updateAvailability',
      );
      _replaceItem(
        item.slug,
        item.copyWith(product: previous, isUpdating: false),
      );
      return const ProductAvailabilityFeedback(shouldShowGenericError: true);
    }
  }

  ProductListItemVm _mapProduct(
    VendorProduct product, {
    bool isUpdating = false,
  }) {
    final localizedName = product.localizedName(_languageCode);
    return ProductListItemVm(
      id: product.id,
      slug: product.slug,
      name: localizedName.isNotEmpty ? localizedName : _unnamedProductLabel,
      imageUrl: product.imageUrl,
      product: product,
      isUpdating: isUpdating,
    );
  }

  void _replaceItem(String slug, ProductListItemVm item) {
    _emit(
      _state.copyWith(
        products: _state.products
            .map((candidate) => candidate.slug == slug ? item : candidate)
            .toList(),
      ),
    );
  }

  void _emit(ProductsListState nextState) {
    _state = nextState;
    notifyListeners();
  }
}

class ProductAvailabilityFeedback {
  const ProductAvailabilityFeedback({
    this.shouldReload = false,
    this.shouldShowConflictMessage = false,
    this.shouldShowGenericError = false,
    this.customMessage,
  });

  const ProductAvailabilityFeedback.noop()
    : shouldReload = false,
      shouldShowConflictMessage = false,
      shouldShowGenericError = false,
      customMessage = null;

  const ProductAvailabilityFeedback.message()
    : shouldReload = false,
      shouldShowConflictMessage = false,
      shouldShowGenericError = false,
      customMessage = '';

  final bool shouldReload;
  final bool shouldShowConflictMessage;
  final bool shouldShowGenericError;
  final String? customMessage;
}
