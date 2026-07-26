import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/features/products/data/repositories/vendor_products_repository.dart';

import 'product_search_field.dart';
import 'products_list.dart';

class ProductsBody extends StatefulWidget {
  const ProductsBody({super.key, this.repository});

  /// Test-only injection seam, forwarded to [ProductsList].
  final VendorProductsRepository? repository;

  @override
  State<ProductsBody> createState() => _ProductsBodyState();
}

class _ProductsBodyState extends State<ProductsBody> {
  static const Duration _searchDebounce = Duration(milliseconds: 300);

  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();

    if (value.isEmpty) {
      setState(() => _query = value);
      return;
    }

    _debounceTimer = Timer(_searchDebounce, () {
      if (mounted) {
        setState(() => _query = value);
      }
    });
  }

  void _resetToDefault() {
    _debounceTimer?.cancel();
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ProductSearchField(
          controller: _searchController,
          onChanged: _onQueryChanged,
          onBack: _resetToDefault,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ProductsList(query: _query, repository: widget.repository),
        ),
      ],
    );
  }
}
