import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/debounced_text_query_controller.dart';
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
  final DebouncedTextQueryController _queryController =
      DebouncedTextQueryController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.translate;

    return Column(
      children: [
        const SizedBox(height: 8),
        ProductSearchField(
          controller: _queryController.textController,
          onChanged: _queryController.onTextChanged,
          onBack: _queryController.reset,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ValueListenableBuilder<String>(
            valueListenable: _queryController.queryNotifier,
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
