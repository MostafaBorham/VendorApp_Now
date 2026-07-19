import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/products/data/models/vendor_product.dart';
import 'package:nowdelivery_vendor_app/features/products/data/repositories/vendor_products_repository.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/exceptions/vendor_products_exception.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:svg_flutter/svg.dart';

import 'product_list_item.dart';
import 'search_results_header.dart';

/// UI model backing a single [ProductListItem]. Wraps the fetched
/// [VendorProduct] — the single source of truth for slug/lock_version/
/// status/stock, all of which the availability toggle needs to persist a
/// change — alongside the display name already resolved for the active
/// locale.
class ProductItem {
  ProductItem({required this.name, required this.product});

  final String name;
  VendorProduct product;

  /// True while an availability write for this specific product is in
  /// flight, so a rapid double-tap is ignored instead of racing two writes
  /// against the same `lock_version` (which would just surface as an
  /// avoidable 409 conflict).
  bool isUpdating = false;

  String? get imageUrl => product.imageUrl;
  bool get isAvailable => product.isAvailable;
}

/// Section: the scrollable list of products, each separated by a thin divider.
///
/// Fetches the vendor's own products from the backend and toggles each item's
/// availability locally. The list is narrowed by [query]; when [query] is
/// empty the full fetched catalogue is shown again.
class ProductsList extends StatefulWidget {
  // The field is private (test-only injection seam) while the constructor
  // parameter stays a public name, so it can't use `this._repository`.
  const ProductsList({super.key, this.query = '', VendorProductsRepository? repository})
    // ignore: prefer_initializing_formals
    : _repository = repository;

  final String query;
  final VendorProductsRepository? _repository;

  @override
  State<ProductsList> createState() => _ProductsListState();
}

class _ProductsListState extends State<ProductsList> {
  late final VendorProductsRepository _repository =
      widget._repository ?? VendorProductsRepository();

  List<ProductItem> _products = [];
  String? _authToken;
  bool _isLoading = true;
  bool _hasError = false;
  bool _didFetchInitialProducts = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Establishing the Localizations dependency has to wait until here —
    // initState() runs too early for dependOnInheritedWidgetOfExactType
    // (what Localizations.localeOf uses under the hood). Guarded so this
    // still only fires once, on the first build.
    if (!_didFetchInitialProducts) {
      _didFetchInitialProducts = true;
      _loadProducts();
    }
  }

  @override
  void dispose() {
    // Only close a repository (and its http.Client) this widget created
    // itself — an injected one is the caller's to dispose.
    if (widget._repository == null) {
      _repository.dispose();
    }
    super.dispose();
  }

  /// Fetches the catalogue. On the very first load (nothing fetched yet)
  /// this drives the full-page loading/error states; on a pull-to-refresh
  /// over an already-loaded list, the existing products stay on screen —
  /// [RefreshIndicator]'s own spinner is the only loading affordance, and a
  /// failure surfaces as a [SnackBar] rather than replacing valid data with
  /// the full-page error state.
  ///
  /// [forceRefresh] bypasses the repository's cache — used for an explicit
  /// pull-to-refresh or retry, where the vendor wants current data rather
  /// than whatever was fetched last time this screen was open.
  Future<void> _loadProducts({bool forceRefresh = false}) async {
    final isInitialLoad = _products.isEmpty;

    if (isInitialLoad) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final languageCode = Localizations.localeOf(context).languageCode;
      final result = await _repository.fetchAllProducts(
        forceRefresh: forceRefresh,
      );

      if (!mounted) return;

      setState(() {
        _authToken = result.token;
        _products = result.products
            .map(
              (product) => ProductItem(
                name: product.localizedName(languageCode),
                product: product,
              ),
            )
            .toList();
        _isLoading = false;
        _hasError = false;
      });
    } catch (_) {
      if (!mounted) return;

      if (isInitialLoad) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      } else {
        _showMessage(context.translate.productsLoadErrorMessage);
      }
    }
  }

  /// Persists the availability switch as the product's publish status
  /// (`published`/`draft`) — the same action the vendor web dashboard's
  /// Active/Inactive switch performs, so the change shows up there too.
  ///
  /// A product that's out of stock can't be turned "available" through this
  /// switch alone (flipping status back to `published` wouldn't make it
  /// purchasable while `stock` is still 0), so that case is rejected up
  /// front rather than silently accepted.
  Future<void> _onAvailabilityChanged(ProductItem item, bool value) async {
    if (item.isUpdating) {
      // A write for this product is already in flight — ignore the extra
      // tap rather than racing two requests against the same lock_version.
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
      final updated = await _repository.setAvailability(
        slug: previous.slug,
        lockVersion: previous.lockVersion,
        isAvailable: value,
      );

      if (!mounted) return;
      setState(() {
        item.product = updated;
        item.isUpdating = false;
      });
    } on VendorProductsException catch (error) {
      if (!mounted) return;
      setState(() {
        item.product = previous;
        item.isUpdating = false;
      });

      if (error.isConflict) {
        _showMessage(context.translate.productAvailabilityConflictError);
        _loadProducts();
      } else {
        _showMessage(context.translate.productAvailabilityUpdateError);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        item.product = previous;
        item.isUpdating = false;
      });
      _showMessage(context.translate.productAvailabilityUpdateError);
    }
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

    // No active search → show the full fetched catalogue without a header.
    // Kept as a (possibly empty) list rather than the search-specific empty
    // state below, whose copy talks about a searched keyword.
    if (query.isEmpty) {
      return _buildList(visibleProducts);
    }

    // Active search → summarise the results, then show the matches or the
    // empty state beneath the header.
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

  /// Wraps non-list states (loading/error/empty) in a scrollable so a pull
  /// gesture still reaches [RefreshIndicator] even when there's nothing —
  /// or not enough — content to scroll on its own.
  Widget _scrollableCenter(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: constraints.maxHeight, child: Center(child: child)),
          ],
        );
      },
    );
  }

  Widget _buildList(List<ProductItem> products) {
    return ListView.separated(
      // Always draggable, even when the catalogue is short or empty, so
      // pull-to-refresh keeps working regardless of item count.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: products.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductListItem(
          // A stable identity (the slug, not the list index) so Flutter
          // keeps matching each row to its own element as the list is
          // filtered/reordered/refreshed, instead of reusing whatever
          // element happened to sit at the same index before.
          key: ValueKey(product.product.slug.isNotEmpty
              ? product.product.slug
              : product.product.id),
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

/// Shown while the catalogue's first page load is in flight — the real row
/// layout ([ProductListItem]) filled with placeholder content and shaded by
/// [Skeletonizer], rather than a generic spinner, so the loading screen
/// already previews the shape of what's coming.
class _ProductsSkeleton extends StatelessWidget {
  const _ProductsSkeleton();

  static const int _itemCount = 6;

  // Two lengths, alternated, so the shaded text bones aren't all identically
  // wide — closer to how real product names actually vary.
  static const List<String> _placeholderNames = [
    'Sample Product Name For The Loading Skeleton',
    'Shorter Placeholder Name',
  ];

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView.separated(
        // Draggable even though there's nothing to actually pull yet, so
        // the same "always scrollable" behaviour holds in every state.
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

/// Shown when a search query matches no products.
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

/// Shown when the vendor's products fail to load — same visual language as
/// [_EmptyState], with a retry action underneath.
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
