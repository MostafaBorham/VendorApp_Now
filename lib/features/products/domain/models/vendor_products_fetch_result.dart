import 'vendor_product.dart';

class VendorProductsFetchResult {
  const VendorProductsFetchResult({
    required this.products,
    required this.token,
    required this.isPartial,
  });

  final List<VendorProduct> products;
  final String token;
  final bool isPartial;
}
