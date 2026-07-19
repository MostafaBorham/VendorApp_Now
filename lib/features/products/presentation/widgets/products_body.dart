import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/features/products/data/repositories/vendor_products_repository.dart';

import 'product_search_field.dart';
import 'products_list.dart';

/// Section: the products screen body.
///
/// Owns the search query so the [ProductSearchField] and [ProductsList] stay in
/// sync: typing narrows the list, while tapping the search field's back button
/// clears the query and brings the default products back.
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

  /// Debounced so a fast typist doesn't re-filter the (possibly large)
  /// products list on every single keystroke — only once typing pauses.
  /// Clearing the field (via its own "X" button) is exempt: an emptied
  /// query applies immediately, since a deliberate clear should feel instant.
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

  /// Restores the default products by clearing any active search
  /// immediately — a deliberate "clear" action shouldn't wait out the
  /// debounce that typed input goes through.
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
