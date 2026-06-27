import 'package:flutter/material.dart';

import 'product_search_field.dart';
import 'products_list.dart';

/// Section: the products screen body.
///
/// Owns the search query so the [ProductSearchField] and [ProductsList] stay in
/// sync: typing narrows the list, while tapping the search field's back button
/// clears the query and brings the default products back.
class ProductsBody extends StatefulWidget {
  const ProductsBody({super.key});

  @override
  State<ProductsBody> createState() => _ProductsBodyState();
}

class _ProductsBodyState extends State<ProductsBody> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) => setState(() => _query = value);

  /// Restores the default products by clearing any active search.
  void _resetToDefault() {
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
        Expanded(child: ProductsList(query: _query)),
      ],
    );
  }
}
