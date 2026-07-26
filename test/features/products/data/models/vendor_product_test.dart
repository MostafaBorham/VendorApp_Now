import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/products/data/mappers/vendor_product_payload_mapper.dart';

void main() {
  group('VendorProductPayloadMapper.fromMap', () {
    test('parses id, slug, lock_version, translations, primary image, status '
        'and stock', () {
      final product = VendorProductPayloadMapper.fromMap({
        'id': 12,
        'slug': 'wireless-headphones',
        'lock_version': 4,
        'name': {'ar': 'سماعات لاسلكية', 'en': 'Wireless Headphones'},
        'status': 'published',
        'stock': 8,
        'in_stock': true,
        'primary_image': {
          'download_url': 'https://example.test/attachments/12/download',
        },
      });

      expect(product.id, 12);
      expect(product.slug, 'wireless-headphones');
      expect(product.lockVersion, 4);
      expect(product.localizedName('en'), 'Wireless Headphones');
      expect(product.localizedName('ar'), 'سماعات لاسلكية');
      expect(product.imageUrl, 'https://example.test/attachments/12/download');
      expect(product.status, 'published');
      expect(product.stock, 8);
      expect(product.inStock, isTrue);
      expect(product.isAvailable, isTrue);
    });

    test('is not available when published but out of stock', () {
      final product = VendorProductPayloadMapper.fromMap({
        'id': 1,
        'slug': 'out-of-stock',
        'name': {'en': 'Out Of Stock Item'},
        'status': 'published',
        'stock': 0,
        'in_stock': false,
      });

      expect(product.isAvailable, isFalse);
    });

    test('is not available when in stock but not published (draft/hidden)', () {
      final product = VendorProductPayloadMapper.fromMap({
        'id': 4,
        'slug': 'draft-item',
        'name': {'en': 'Draft Item'},
        'status': 'draft',
        'stock': 5,
        'in_stock': true,
      });

      expect(product.isAvailable, isFalse);
    });

    test('derives in_stock from stock when the flag is missing', () {
      final product = VendorProductPayloadMapper.fromMap({
        'id': 5,
        'slug': 'derived',
        'name': {'en': 'Derived'},
        'status': 'published',
        'stock': 3,
      });

      expect(product.inStock, isTrue);
      expect(product.isAvailable, isTrue);
    });

    test('falls back to any available translation when the requested '
        'locale is missing', () {
      final product = VendorProductPayloadMapper.fromMap({
        'id': 2,
        'slug': 'arabic-only',
        'name': {'ar': 'منتج'},
        'status': 'published',
        'stock': 1,
        'in_stock': true,
      });

      expect(product.localizedName('en'), 'منتج');
    });

    test('imageUrl is null when there is no primary image', () {
      final product = VendorProductPayloadMapper.fromMap({
        'id': 3,
        'slug': 'no-image',
        'name': {'en': 'No Image'},
        'status': 'published',
        'stock': 1,
        'in_stock': true,
        'primary_image': null,
      });

      expect(product.imageUrl, isNull);
    });

    test('id parses from a numeric string', () {
      final product = VendorProductPayloadMapper.fromMap({
        'id': '7',
        'slug': 'stringy-id',
        'name': {'en': 'Stringy Id'},
        'status': 'published',
        'stock': 1,
        'in_stock': true,
      });

      expect(product.id, 7);
    });
  });

  group('VendorProduct.copyWith', () {
    test('overrides status and lock_version while keeping other fields', () {
      final product = VendorProductPayloadMapper.fromMap({
        'id': 9,
        'slug': 'toggle-me',
        'lock_version': 1,
        'name': {'en': 'Toggle Me'},
        'status': 'published',
        'stock': 2,
        'in_stock': true,
      });

      final updated = product.copyWith(status: 'draft', lockVersion: 2);

      expect(updated.status, 'draft');
      expect(updated.lockVersion, 2);
      expect(updated.isAvailable, isFalse);
      expect(updated.slug, 'toggle-me');
      expect(updated.stock, 2);
    });
  });
}
