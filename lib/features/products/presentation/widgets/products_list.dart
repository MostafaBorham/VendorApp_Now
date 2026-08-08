import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/products/application/products_providers.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/contracts/vendor_products_repository.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/usecases/products_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/controllers/products_list_controller.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/controllers/products_list_state.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:svg_flutter/svg.dart';

import 'product_list_item.dart';
import 'search_results_header.dart';

class ProductsList extends ConsumerStatefulWidget {
  const ProductsList({
    super.key,
    this.query = '',
    this.repository,
    this.languageCode = 'en',
    this.unnamedProductLabel = '',
    this.loadErrorMessage = '',
    this.partialLoadMessage = '',
  });

  final String query;
  final VendorProductsRepositoryContract? repository;
  final String languageCode;
  final String unnamedProductLabel;
  final String loadErrorMessage;
  final String partialLoadMessage;

  @override
  ConsumerState<ProductsList> createState() => _ProductsListState();
}

class _ProductsListState extends ConsumerState<ProductsList> {
  late ProductsListController _controller;
  List<ProductListItemVm>? _cachedVisibleSource;
  String _cachedVisibleQuery = '';
  List<ProductListItemVm> _cachedVisibleProducts = const [];

  @override
  void initState() {
    super.initState();
    _controller = _createController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.loadProducts();
      }
    });
  }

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

  @override
  void didUpdateWidget(covariant ProductsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.repository != widget.repository) {
      _controller.dispose();
      _controller = _createController();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller.loadProducts();
        }
      });
      return;
    }

    _controller.updateLocalization(
      languageCode: widget.languageCode,
      unnamedProductLabel: widget.unnamedProductLabel,
      loadErrorMessage: widget.loadErrorMessage,
      partialLoadMessage: widget.partialLoadMessage,
    );
  }

  ProductsListController _createController() {
    return ProductsListController(
      fetchVendorProducts: _fetchVendorProducts,
      setProductAvailability: _setProductAvailability,
      languageCode: widget.languageCode,
      unnamedProductLabel: widget.unnamedProductLabel,
      loadErrorMessage: widget.loadErrorMessage,
      partialLoadMessage: widget.partialLoadMessage,
      onMessage: _showMessage,
    );
  }

  Future<void> _onAvailabilityChanged(
    ProductListItemVm item,
    bool value,
  ) async {
    if (item.slug.isEmpty) {
      _showMessage(context.translate.productAvailabilityUpdateError);
      return;
    }
    if (value && item.product.stock <= 0) {
      _showMessage(context.translate.productOutOfStockCannotEnable);
      return;
    }

    final feedback = await _controller.updateAvailability(item, value);
    if (!mounted) {
      return;
    }
    if (feedback.shouldShowConflictMessage) {
      _showMessage(context.translate.productAvailabilityConflictError);
    } else if (feedback.customMessage?.trim().isNotEmpty == true) {
      _showMessage(feedback.customMessage!);
    } else if (feedback.shouldShowGenericError) {
      _showMessage(context.translate.productAvailabilityUpdateError);
    }
    if (feedback.shouldReload) {
      await _controller.loadProducts();
    }
  }

  void _showMessage(String message) {
    AppToast.showError(context, message);
  }

  List<ProductListItemVm> _visibleProducts(ProductsListState state) {
    final query = widget.query.trim().toLowerCase();
    if (identical(_cachedVisibleSource, state.products) &&
        _cachedVisibleQuery == query) {
      return _cachedVisibleProducts;
    }

    final products = state.products;
    if (query.isEmpty) {
      _cachedVisibleSource = products;
      _cachedVisibleQuery = query;
      _cachedVisibleProducts = products;
      return products;
    }
    final visibleProducts = products
        .where((product) => product.name.toLowerCase().contains(query))
        .toList(growable: false);
    _cachedVisibleSource = products;
    _cachedVisibleQuery = query;
    _cachedVisibleProducts = visibleProducts;
    return visibleProducts;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return RefreshIndicator(
          onRefresh: () => _controller.loadProducts(forceRefresh: true),
          child: _buildBody(_controller.state),
        );
      },
    );
  }

  Widget _buildBody(ProductsListState state) {
    if (state.isLoading) {
      return const _ProductsSkeleton();
    }

    if (state.hasError) {
      return _scrollableCenter(
        _ErrorState(
          onRetry: () => _controller.loadProducts(forceRefresh: true),
        ),
      );
    }

    final visibleProducts = _visibleProducts(state);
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

  Widget _buildList(List<ProductListItemVm> products) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: products.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
      itemBuilder: (context, index) {
        final product = products[index];
        return _ProductListRow(
          key: ValueKey(product.slug.isNotEmpty ? product.slug : product.id),
          listenable: _controller.listenableFor(product),
          authToken: _controller.state.authToken,
          onAvailabilityChanged: _onAvailabilityChanged,
        );
      },
    );
  }
}

class _ProductListRow extends StatelessWidget {
  const _ProductListRow({
    super.key,
    required this.listenable,
    required this.authToken,
    required this.onAvailabilityChanged,
  });

  final ValueListenable<ProductListItemVm> listenable;
  final String? authToken;
  final Future<void> Function(ProductListItemVm item, bool value)
  onAvailabilityChanged;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ProductListItemVm>(
      valueListenable: listenable,
      builder: (context, item, _) {
        return ProductListItem(
          name: item.name,
          imageUrl: item.imageUrl,
          authToken: authToken,
          isAvailable: item.isAvailable,
          isUpdating: item.isUpdating,
          onAvailabilityChanged: (value) => onAvailabilityChanged(item, value),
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
