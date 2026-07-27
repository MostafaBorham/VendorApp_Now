import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/products/data/mappers/vendor_product_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/models/vendor_product.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/models/vendor_products_fetch_result.dart';
import 'package:nowdelivery_vendor_app/features/products/data/repositories/vendor_products_repository.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/widgets/availability_toggle.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/widgets/product_list_item.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/widgets/products_list.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// `ProductsList` reads the cached auth token (for the image-request header)
/// via the real `LocalStorageService`, which talks to `flutter_secure_storage`
/// over a platform channel — unavailable in widget tests, so it's stubbed out
/// here rather than reworking production code around this single call.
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

/// A fake that returns whatever [responses] yields next, one item per call,
/// and blocks on [gate] (when set) until the test lets it resolve — so the
/// widget test can inspect on-screen state mid-refresh.
class FakeVendorProductsRepository extends VendorProductsRepository {
  FakeVendorProductsRepository(this.responses);

  final List<List<VendorProduct>> responses;
  int fetchCallCount = 0;
  int setAvailabilityCallCount = 0;
  Completer<void>? gate;
  Completer<void>? setAvailabilityGate;

  @override
  Future<VendorProductsFetchResult> fetchAllProducts({
    bool forceRefresh = false,
  }) async {
    final index = fetchCallCount;
    fetchCallCount++;

    if (gate != null) {
      await gate!.future;
    }

    return VendorProductsFetchResult(
      products: responses[index.clamp(0, responses.length - 1)],
      token: 'fake-token',
      isPartial: false,
    );
  }

  @override
  Future<VendorProduct> setAvailability({
    required String slug,
    required int lockVersion,
    required bool isAvailable,
  }) async {
    setAvailabilityCallCount++;

    if (setAvailabilityGate != null) {
      await setAvailabilityGate!.future;
    }

    return VendorProductPayloadMapper.fromMap({
      'id': 1,
      'slug': slug,
      'lock_version': lockVersion + 1,
      'name': {'en': 'First Product'},
      'status': isAvailable ? 'published' : 'draft',
      'stock': 5,
      'in_stock': isAvailable,
    });
  }

  @override
  void dispose() {}
}

Widget _buildTestable(FakeVendorProductsRepository repository) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: ProductsList(repository: repository)),
  );
}

Future<void> _pullToRefresh(WidgetTester tester) async {
  await tester.fling(find.byType(ListView).first, const Offset(0, 300), 1000);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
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

  testWidgets('fetches the catalogue once on the initial load', (tester) async {
    final repository = FakeVendorProductsRepository([
      [_product(1, 'First Product')],
    ]);

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(find.text('First Product'), findsOneWidget);
    expect(repository.fetchCallCount, 1);
  });

  testWidgets(
    'shows a skeletonized placeholder list while the initial load is in '
    'flight, replaced by the real data once it resolves',
    (tester) async {
      final repository = FakeVendorProductsRepository([
        [_product(1, 'First Product')],
      ]);
      repository.gate = Completer<void>();

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pump();

      // Mid-load: a shaded skeleton stands in for the real row layout —
      // no real product data has arrived yet. Skeletonizer itself is
      // abstract (the instantiated widget is a private subclass), so its
      // public SkeletonizerScope is what's actually findable in the tree.
      expect(
        tester
            .widget<SkeletonizerScope>(find.byType(SkeletonizerScope))
            .enabled,
        isTrue,
      );
      expect(find.byType(ProductListItem), findsNWidgets(6));
      expect(find.text('First Product'), findsNothing);

      repository.gate!.complete();
      await tester.pumpAndSettle();

      // Once loaded, the skeleton is gone and the real row is showing.
      expect(find.byType(SkeletonizerScope), findsNothing);
      expect(find.text('First Product'), findsOneWidget);
    },
  );

  testWidgets(
    'pulling down re-fetches the catalogue and shows the refreshed data',
    (tester) async {
      final repository = FakeVendorProductsRepository([
        [_product(1, 'First Product')],
        [_product(2, 'Second Product')],
      ]);

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();
      expect(find.text('First Product'), findsOneWidget);

      await _pullToRefresh(tester);
      await tester.pumpAndSettle();

      expect(repository.fetchCallCount, 2);
      expect(find.text('Second Product'), findsOneWidget);
      expect(find.text('First Product'), findsNothing);
    },
  );

  testWidgets(
    'keeps the current list visible while a pull-to-refresh is in flight',
    (tester) async {
      final repository = FakeVendorProductsRepository([
        [_product(1, 'First Product')],
        [_product(1, 'First Product')],
      ]);
      repository.gate = Completer<void>();

      await tester.pumpWidget(_buildTestable(repository));

      // The gate was armed before the widget was even pumped, so it also
      // blocks the initial load — release it now; the point of this test
      // is what stays on screen during the *refresh* below, not this load.
      repository.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('First Product'), findsOneWidget);

      // Re-arm the gate before triggering the refresh so this second call
      // blocks until the test releases it.
      repository.gate = Completer<void>();
      await tester.fling(
        find.byType(ListView).first,
        const Offset(0, 300),
        1000,
      );
      await tester.pump();

      // Mid-refresh: the previously loaded product must still be on
      // screen — RefreshIndicator's own spinner is doing the work, our
      // full-page loading state must not have kicked in and replaced it.
      expect(find.text('First Product'), findsOneWidget);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);

      repository.gate!.complete();
      await tester.pumpAndSettle();

      expect(find.text('First Product'), findsOneWidget);
    },
  );

  testWidgets(
    'a rapid double-tap on the availability toggle only issues one write',
    (tester) async {
      final repository = FakeVendorProductsRepository([
        [_product(1, 'First Product')],
      ]);
      repository.setAvailabilityGate = Completer<void>();

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      final switchGesture = find
          .descendant(
            of: find.byType(AvailabilityToggle),
            matching: find.byType(GestureDetector),
          )
          .first;

      // Two taps in quick succession, before the (gated) first write
      // resolves. The second must be swallowed — both by the logical
      // isUpdating guard and by the IgnorePointer it drives — rather than
      // firing a second, overlapping request.
      await tester.tap(switchGesture);
      await tester.pump();
      // Expected to miss: IgnorePointer now covers this exact spot, which
      // is the point being proven here.
      await tester.tap(switchGesture, warnIfMissed: false);
      await tester.pump();

      expect(repository.setAvailabilityCallCount, 1);

      repository.setAvailabilityGate!.complete();
      await tester.pumpAndSettle();

      expect(repository.setAvailabilityCallCount, 1);
    },
  );
}
