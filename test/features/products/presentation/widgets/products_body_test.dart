import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/products/data/mappers/vendor_product_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/entities/vendor_products_fetch_result.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/entities/vendor_product.dart';
import 'package:nowdelivery_vendor_app/features/products/data/repositories/vendor_products_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/widgets/products_body.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `ProductsList` (nested inside `ProductsBody`) reads the cached auth token
/// via the real `LocalStorageService`, which talks to `flutter_secure_storage`
/// over a platform channel — unavailable in widget tests, so it's stubbed.
const _secureStorageChannel = MethodChannel(
  'plugins.it_nomads.com/flutter_secure_storage',
);

VendorProduct _product(int id, String name) {
  return VendorProductPayloadMapper.fromMap({
    'id': id,
    'slug': 'product-$id',
    'lock_version': 1,
    'name': {'en': name},
    'status': 'published',
    'stock': 5,
    'in_stock': true,
  });
}

class FakeVendorProductsRepository extends VendorProductsRepositoryImpl {
  final List<VendorProduct> products = [
    _product(1, 'Wireless Mouse'),
    _product(2, 'Wired Keyboard'),
  ];

  @override
  Future<VendorProductsFetchResult> fetchAllProducts({
    bool forceRefresh = false,
  }) async => VendorProductsFetchResult(
    products: products,
    token: 'fake-token',
    isPartial: false,
  );

  @override
  void dispose() {}
}

Widget _buildTestable(FakeVendorProductsRepository repository) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: ProductsBody(repository: repository)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_secureStorageChannel, (call) async {
          switch (call.method) {
            case 'readAll':
              return <String, String>{};
            default:
              return null;
          }
        });
  });

  testWidgets(
    'typing does not narrow the list until the debounce window elapses',
    (tester) async {
      final repository = FakeVendorProductsRepository();
      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(find.text('Wireless Mouse'), findsOneWidget);
      expect(find.text('Wired Keyboard'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Mouse');
      // Well before the 300ms debounce elapses — both products still show.
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Wireless Mouse'), findsOneWidget);
      expect(find.text('Wired Keyboard'), findsOneWidget);

      // Past the debounce window — the filter has now applied.
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Wireless Mouse'), findsOneWidget);
      expect(find.text('Wired Keyboard'), findsNothing);
    },
  );

  testWidgets(
    'rapid keystrokes only filter once, using the final typed value',
    (tester) async {
      final repository = FakeVendorProductsRepository();
      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      final field = find.byType(TextField);

      // Each keystroke arrives before the previous debounce timer fires,
      // so only the last one should ever actually apply.
      await tester.enterText(field, 'W');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(field, 'Wi');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(field, 'Wired');
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Wired Keyboard'), findsOneWidget);
      expect(find.text('Wireless Mouse'), findsNothing);
    },
  );

  testWidgets('clearing the query applies immediately, without waiting', (
    tester,
  ) async {
    final repository = FakeVendorProductsRepository();
    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    final field = find.byType(TextField);

    await tester.enterText(field, 'Mouse');
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Wired Keyboard'), findsNothing);

    await tester.enterText(field, '');
    await tester.pump();

    expect(find.text('Wireless Mouse'), findsOneWidget);
    expect(find.text('Wired Keyboard'), findsOneWidget);
  });
}
