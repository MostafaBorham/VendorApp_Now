import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import 'product_list_item.dart';
import 'search_results_header.dart';

/// Lightweight UI model backing a single [ProductListItem].
class ProductItem {
  ProductItem({required this.name, this.isAvailable = false});

  final String name;
  bool isAvailable;
}

/// Section: the scrollable list of products, each separated by a thin divider.
///
/// Owns the sample data and toggles each item's availability locally. The list
/// is narrowed by [query]; when [query] is empty the full default catalogue is
/// shown again.
class ProductsList extends StatefulWidget {
  const ProductsList({super.key, this.query = ''});

  final String query;

  @override
  State<ProductsList> createState() => _ProductsListState();
}

class _ProductsListState extends State<ProductsList> {
  final List<ProductItem> _products = [
    ProductItem(
      name: 'Huawei MateBook D 16, Core I5, 16GB, 512GB, 16 Inches, Silver',
      isAvailable: false,
    ),
    ProductItem(
      name: 'Huawei MateBook D 16, Core I5, 16GB, 512GB, 16 Inches, Silver',
      isAvailable: true,
    ),
  ];

  List<ProductItem> get _visibleProducts {
    final query = widget.query.trim().toLowerCase();
    if (query.isEmpty) return _products;
    return _products
        .where((product) => product.name.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleProducts = _visibleProducts;
    final query = widget.query.trim();

    // No active search → show the full default catalogue without a header.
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
              ? _EmptyState()
              : _buildList(visibleProducts),
        ),
      ],
    );
  }

  Widget _buildList(List<ProductItem> products) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: products.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductListItem(
          name: product.name,
          isAvailable: product.isAvailable,
          onAvailabilityChanged: (value) =>
              setState(() => product.isAvailable = value),
        );
      },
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
