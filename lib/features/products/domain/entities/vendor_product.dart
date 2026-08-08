class VendorProduct {
  const VendorProduct({
    required this.id,
    required this.slug,
    required this.lockVersion,
    required this.nameTranslations,
    required this.imageUrl,
    required this.status,
    required this.stock,
    required this.inStock,
  });

  final int id;
  final String slug;
  final int lockVersion;
  final Map<String, String> nameTranslations;
  final String? imageUrl;
  final String status;
  final int stock;
  final bool inStock;

  bool get isAvailable => status == 'published' && inStock;

  VendorProduct copyWith({String? status, int? lockVersion}) {
    return VendorProduct(
      id: id,
      slug: slug,
      lockVersion: lockVersion ?? this.lockVersion,
      nameTranslations: nameTranslations,
      imageUrl: imageUrl,
      status: status ?? this.status,
      stock: stock,
      inStock: inStock,
    );
  }

  String localizedName(String languageCode) {
    final translation = nameTranslations[languageCode];
    if (translation != null && translation.isNotEmpty) {
      return translation;
    }
    return nameTranslations.values.firstWhere(
      (value) => value.isNotEmpty,
      orElse: () => '',
    );
  }
}
