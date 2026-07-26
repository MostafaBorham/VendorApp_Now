import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/contracts/vendor_products_repository.dart';

import 'product_search_field.dart';
import 'products_list.dart';

class ProductsBody extends StatefulWidget {
  const ProductsBody({super.key, this.repository});

  final VendorProductsRepositoryContract? repository;

  @override
  State<ProductsBody> createState() => _ProductsBodyState();
}

class _ProductsBodyState extends State<ProductsBody> {
  static const Duration _searchDebounce = Duration(milliseconds: 300);

  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _queryNotifier = ValueNotifier<String>('');
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _queryNotifier.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();

    if (value.isEmpty) {
      _queryNotifier.value = value;
      return;
    }

    _debounceTimer = Timer(_searchDebounce, () {
      if (mounted) {
        _queryNotifier.value = value;
      }
    });
  }

  void _resetToDefault() {
    _debounceTimer?.cancel();
    _searchController.clear();
    _queryNotifier.value = '';
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.translate;

    return Column(
      children: [
        ProductSearchField(
          controller: _searchController,
          onChanged: _onQueryChanged,
          onBack: _resetToDefault,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ValueListenableBuilder<String>(
            valueListenable: _queryNotifier,
            builder: (context, query, _) {
              return ProductsList(
                query: query,
                repository: widget.repository,
                languageCode: Localizations.localeOf(context).languageCode,
                unnamedProductLabel: localization.productsUnnamedProduct,
                loadErrorMessage: localization.productsLoadErrorMessage,
                partialLoadMessage: localization.productsPartialLoadMessage,
              );
            },
          ),
        ),
      ],
    );
  }
}
