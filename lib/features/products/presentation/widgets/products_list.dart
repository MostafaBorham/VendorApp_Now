import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/products/application/products_providers.dart';
import 'package:nowdelivery_vendor_app/features/products/application/products_commands.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/contracts/vendor_products_repository.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/usecases/products_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/models/vendor_product.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:svg_flutter/svg.dart';

import 'product_list_item.dart';
import 'search_results_header.dart';

class ProductItem {
  ProductItem({required this.name, required this.product});

  final String name;
  VendorProduct product;

  bool isUpdating = false;

  String? get imageUrl => product.imageUrl;
  bool get isAvailable => product.isAvailable;
}

class ProductsList extends ConsumerStatefulWidget {
  const ProductsList({super.key, this.query = '', this.repository});
  final String query;
  final VendorProductsRepositoryContract? repository;

  @override
  ConsumerState<ProductsList> createState() => _ProductsListState();
}

class _ProductsListState extends ConsumerState<ProductsList> {
  List<ProductItem> _products = [];
  String? _authToken;
  bool _isLoading = true;
  bool _hasError = false;
  bool _didFetchInitialProducts = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_didFetchInitialProducts) {
      _didFetchInitialProducts = true;
      _loadProducts();
    }
  }

  int _fetchGeneration = 0;

  FetchVendorProductsUseCase get _fetchVendorProducts {
    final repository = widget.repository;
    if (repository != null) {
      return FetchVendorProductsUseCase(repository);
    }
    return ref.read(fetchVendorProductsUseCaseProvider);
  }

  SetProductAvailabilityUseCase get _setProductAvailability {
    final repository = widget.repository;
    if (repository != null) {
      return SetProductAvailabilityUseCase(repository);
    }
    return ref.read(setProductAvailabilityUseCaseProvider);
  }

  Future<void> _loadProducts({bool forceRefresh = false}) async {
    final isInitialLoad = _products.isEmpty;
    final generation = ++_fetchGeneration;

    if (isInitialLoad) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final languageCode = Localizations.localeOf(context).languageCode;
      final result = await _fetchVendorProducts(
        FetchVendorProductsQuery(forceRefresh: forceRefresh),
      );
      final data = result.dataOrNull;
      final failure = result.failureOrNull;
      if (data == null) {
        if (!mounted || generation != _fetchGeneration) return;
        if (isInitialLoad) {
          setState(() {
            _hasError = true;
            _isLoading = false;
          });
        } else {
          _showMessage(
            failure?.hasMessage == true
                ? failure!.message!
                : context.translate.productsLoadErrorMessage,
          );
        }
        return;
      }

      if (!mounted || generation != _fetchGeneration) return;

      setState(() {
        _authToken = data.token;
        _products = data.products
            .map(
              (product) => ProductItem(
                name: product.localizedName(languageCode).isNotEmpty
                    ? product.localizedName(languageCode)
                    : context.translate.productsUnnamedProduct,
                product: product,
              ),
            )
            .toList();
        _isLoading = false;
        _hasError = false;
      });

      if (data.isPartial) {
        _showMessage(context.translate.productsPartialLoadMessage);
      }
    } catch (error, stack) {
      if (!mounted || generation != _fetchGeneration) return;

      if (isInitialLoad) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      } else {
        CrashReporter.recordError(
          error,
          stack,
          reason: 'ProductsList._loadProducts',
        );
        _showMessage(context.translate.productsLoadErrorMessage);
      }
    }
  }

  Future<void> _onAvailabilityChanged(ProductItem item, bool value) async {
    if (item.isUpdating) {
      return;
    }

    if (item.product.slug.isEmpty) {
      _showMessage(context.translate.productAvailabilityUpdateError);
      return;
    }

    if (value && item.product.stock <= 0) {
      _showMessage(context.translate.productOutOfStockCannotEnable);
      return;
    }

    final previous = item.product;

    setState(() {
      item.isUpdating = true;
      item.product = previous.copyWith(status: value ? 'published' : 'draft');
    });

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
        if (!mounted) return;
        _applyUpdatedProduct(item, previous, isUpdating: false);
        if (failure?.isConflictFailure == true) {
          _showMessage(context.translate.productAvailabilityConflictError);
          _loadProducts();
        } else {
          _showMessage(
            failure?.hasMessage == true
                ? failure!.message!
                : context.translate.productAvailabilityUpdateError,
          );
        }
        return;
      }

      if (!mounted) return;
      _applyUpdatedProduct(item, updated, isUpdating: false);
    } on AppFailure catch (error) {
      if (!mounted) return;
      _applyUpdatedProduct(item, previous, isUpdating: false);
      if (error.isConflictFailure) {
        _showMessage(context.translate.productAvailabilityConflictError);
        _loadProducts();
      } else {
        _showMessage(context.translate.productAvailabilityUpdateError);
      }
    } catch (error, stack) {
      if (!mounted) return;
      CrashReporter.recordError(
        error,
        stack,
        reason: 'ProductsList._onAvailabilityChanged',
      );
      _applyUpdatedProduct(item, previous, isUpdating: false);
      _showMessage(context.translate.productAvailabilityUpdateError);
    }
  }

  void _applyUpdatedProduct(
    ProductItem item,
    VendorProduct updated, {
    required bool isUpdating,
  }) {
    setState(() {
      final index = _products.indexWhere(
        (candidate) => candidate.product.slug == item.product.slug,
      );
      final target = index != -1 ? _products[index] : item;
      target.product = updated;
      target.isUpdating = isUpdating;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<ProductItem> get _visibleProducts {
    final query = widget.query.trim().toLowerCase();
    if (query.isEmpty) return _products;
    return _products
        .where((product) => product.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => _loadProducts(forceRefresh: true),
      child: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const _ProductsSkeleton();
    }

    if (_hasError) {
      return _scrollableCenter(
        _ErrorState(onRetry: () => _loadProducts(forceRefresh: true)),
      );
    }

    final visibleProducts = _visibleProducts;
    final query = widget.query.trim();

    if (query.isEmpty) {
      return _buildList(visibleProducts);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: SearchResultsHeader(
            query: query,
            count: visibleProducts.length,
          ),
        ),
        Expanded(
          child: visibleProducts.isEmpty
              ? _scrollableCenter(_EmptyState())
              : _buildList(visibleProducts),
        ),
      ],
    );
  }

  Widget _scrollableCenter(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: constraints.maxHeight,
              child: Center(child: child),
            ),
          ],
        );
      },
    );
  }

  Widget _buildList(List<ProductItem> products) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: products.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductListItem(
          key: ValueKey(
            product.product.slug.isNotEmpty
                ? product.product.slug
                : product.product.id,
          ),
          name: product.name,
          imageUrl: product.imageUrl,
          authToken: _authToken,
          isAvailable: product.isAvailable,
          isUpdating: product.isUpdating,
          onAvailabilityChanged: (value) =>
              _onAvailabilityChanged(product, value),
        );
      },
    );
  }
}

class _ProductsSkeleton extends StatelessWidget {
  const _ProductsSkeleton();

  static const int _itemCount = 6;

  static const List<String> _placeholderNames = [
    'Sample Product Name For The Loading Skeleton',
    'Shorter Placeholder Name',
  ];

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _itemCount,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
        itemBuilder: (context, index) => ProductListItem(
          name: _placeholderNames[index % _placeholderNames.length],
          isAvailable: true,
          onAvailabilityChanged: (_) {},
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,

        children: [
          SvgPicture.asset(AppSvgIcons.notFoundIcon),
          const SizedBox(height: 16),
          CommonText(
            context.translate.productsEmptyTitle,
            fontSize: 24,
            weight: FontWeight.w600,
            color: AppColors.neutral1200,
          ),
          CommonText(
            context.translate.productsEmptyMessage,
            fontSize: 18,
            weight: FontWeight.w500,
            color: AppColors.neutral600,
            alignment: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(AppSvgIcons.notFoundIcon),
          const SizedBox(height: 16),
          CommonText(
            context.translate.productsLoadErrorTitle,
            fontSize: 24,
            weight: FontWeight.w600,
            color: AppColors.neutral1200,
          ),
          CommonText(
            context.translate.productsLoadErrorMessage,
            fontSize: 18,
            weight: FontWeight.w500,
            color: AppColors.neutral600,
            alignment: TextAlign.center,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onRetry,
            child: CommonText(
              context.translate.retryButtonLabel,
              fontSize: 16,
              weight: FontWeight.w600,
              color: AppColors.primary500Main,
            ),
          ),
        ],
      ),
    );
  }
}
