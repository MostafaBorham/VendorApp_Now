import 'package:flutter/foundation.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/optimistic_mutation_runner.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/request_tracking_change_notifier.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/usecases/products_commands.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/entities/vendor_product.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/usecases/products_use_cases.dart';

import 'products_list_state.dart';

class ProductsListController extends ChangeNotifier
    with RequestTrackingChangeNotifier {
  ProductsListController({
    required this._fetchVendorProducts,
    required this._setProductAvailability,
    required this._languageCode,
    required this._unnamedProductLabel,
    required this._loadErrorMessage,
    required this._partialLoadMessage,
    required this._onMessage,
  });

  final FetchVendorProductsUseCase _fetchVendorProducts;
  final SetProductAvailabilityUseCase _setProductAvailability;
  final ValueChanged<String> _onMessage;
  final Map<String, ProductListItemNotifier> _itemNotifiers = {};

  List<ProductListItemVm> _products = const [];

  ProductsListState _state = ProductsListState.initial();
  ProductsListState get state => _state;

  String _languageCode;
  String _unnamedProductLabel;
  String _loadErrorMessage;
  String _partialLoadMessage;

  ValueListenable<ProductListItemVm> listenableFor(ProductListItemVm item) {
    return _itemNotifiers[_itemKey(item)]!;
  }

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
    if (_products.isEmpty) {
      return;
    }

    if (isDisposed) {
      return;
    }

    _replaceProducts(
      _products
          .map(
            (product) =>
                _mapProduct(product.product, isUpdating: product.isUpdating),
          )
          .toList(growable: false),
      authToken: _state.authToken,
      isLoading: _state.isLoading,
      hasError: _state.hasError,
    );
  }

  Future<void> loadProducts({bool forceRefresh = false}) async {
    final isInitialLoad = _state.products.isEmpty;
    final generation = beginTrackedRequest();

    if (isInitialLoad) {
      _emit(_state.copyWith(isLoading: true, hasError: false));
    }

    try {
      final result = await _fetchVendorProducts(
        FetchVendorProductsQuery(forceRefresh: forceRefresh),
      );
      if (shouldIgnoreTrackedRequest(generation)) {
        return;
      }

      final data = result.dataOrNull;
      final failure = result.failureOrNull;
      if (data == null) {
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

      _replaceProducts(
        data.products
            .map((product) => _mapProduct(product))
            .toList(growable: false),
        authToken: data.token,
        isLoading: false,
        hasError: false,
      );
      if (data.isPartial) {
        _onMessage(_partialLoadMessage);
      }
    } catch (error, stack) {
      if (shouldIgnoreTrackedRequest(generation)) {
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
    if (isDisposed) {
      return const ProductAvailabilityFeedback.noop();
    }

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
    final optimisticItem = item.copyWith(
      isUpdating: true,
      product: previous.copyWith(status: value ? 'published' : 'draft'),
    );

    final outcome = await runOptimisticMutation<AppResult<VendorProduct>>(
      applyOptimistic: () => _replaceItem(item.slug, optimisticItem),
      action: () => _setProductAvailability(
        SetProductAvailabilityCommand(
          slug: previous.slug,
          lockVersion: previous.lockVersion,
          isAvailable: value,
        ),
      ),
      isActive: () => !isDisposed,
      commit: (result) {
        final updated = result.dataOrNull;
        if (updated == null) {
          _replaceItem(
            item.slug,
            item.copyWith(product: previous, isUpdating: false),
          );
          return;
        }
        _replaceItem(item.slug, _mapProduct(updated, isUpdating: false));
      },
      rollback: () {
        _replaceItem(
          item.slug,
          item.copyWith(product: previous, isUpdating: false),
        );
      },
      onUnexpectedError: (error, stack) {
        CrashReporter.recordError(
          error,
          stack,
          reason: 'ProductsListController.updateAvailability',
        );
      },
    );

    if (isDisposed) {
      return const ProductAvailabilityFeedback.noop();
    }

    final result = outcome.data;
    final failure = result?.failureOrNull ?? outcome.failure;
    final updated = result?.dataOrNull;
    if (updated != null) {
      return const ProductAvailabilityFeedback.noop();
    }

    final isConflict = failure?.isConflictFailure == true;
    return ProductAvailabilityFeedback(
      shouldReload: isConflict,
      shouldShowConflictMessage: isConflict,
      shouldShowGenericError: !isConflict,
      customMessage: failure?.message,
    );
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
    if (isDisposed) {
      return;
    }

    final nextProducts = _products
        .map((candidate) => candidate.slug == slug ? item : candidate)
        .toList(growable: false);
    _products = List<ProductListItemVm>.unmodifiable(nextProducts);
    _itemNotifiers[_itemKey(item)]?.replace(item);
  }

  void _replaceProducts(
    List<ProductListItemVm> products, {
    required String? authToken,
    required bool isLoading,
    required bool hasError,
  }) {
    if (isDisposed) {
      return;
    }

    final nextProducts = List<ProductListItemVm>.unmodifiable(products);
    final nextKeys = nextProducts.map(_itemKey).toSet();
    final removedKeys = _itemNotifiers.keys
        .where((key) => !nextKeys.contains(key))
        .toList(growable: false);
    for (final key in removedKeys) {
      _itemNotifiers.remove(key)?.dispose();
    }

    for (final product in nextProducts) {
      final key = _itemKey(product);
      final notifier = _itemNotifiers[key];
      if (notifier == null) {
        _itemNotifiers[key] = ProductListItemNotifier(product);
      } else {
        notifier.replace(product);
      }
    }

    _products = nextProducts;
    _emit(
      _state.copyWith(
        products: nextProducts,
        authToken: authToken,
        clearAuthToken: authToken == null,
        isLoading: isLoading,
        hasError: hasError,
      ),
    );
  }

  String _itemKey(ProductListItemVm item) {
    return item.slug.isNotEmpty ? item.slug : 'id:${item.id}';
  }

  void _emit(ProductsListState nextState) {
    if (isDisposed) {
      return;
    }

    _state = nextState;
    notifyListenersIfActive();
  }

  @override
  void dispose() {
    if (isDisposed) {
      return;
    }

    _products = const [];
    for (final notifier in _itemNotifiers.values) {
      notifier.dispose();
    }
    _itemNotifiers.clear();
    super.dispose();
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
