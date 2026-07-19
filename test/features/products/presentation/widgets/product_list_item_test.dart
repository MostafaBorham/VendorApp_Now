import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/widgets/product_list_item.dart';
import 'package:skeletonizer/skeletonizer.dart';

Widget _buildTestable({
  String? imageUrl,
  bool isAvailable = true,
  bool isUpdating = false,
}) {
  return MaterialApp(
    home: Scaffold(
      body: ProductListItem(
        name: 'Test Product',
        imageUrl: imageUrl,
        isAvailable: isAvailable,
        isUpdating: isUpdating,
        onAvailabilityChanged: (_) {},
      ),
    ),
  );
}

void main() {
  testWidgets('shows the placeholder asset when there is no image URL', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestable(imageUrl: null));
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('shows the placeholder asset when the image URL is empty', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestable(imageUrl: ''));
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets(
    'shows a Skeletonizer/Bone shimmer while the network image is loading',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(imageUrl: 'https://example.test/product.jpg'),
      );

      // First frame: the cached_network_image request is in flight and
      // hasn't failed yet, so the Bone placeholder is showing, shaded by an
      // enabled Skeletonizer — the same mechanism the whole-page loading
      // skeleton uses (see _ProductsSkeleton in products_list.dart), just
      // scoped to this one image. Bone itself is abstract (Bone.square
      // instantiates a private subclass), so its concrete, always-present
      // BoneRenderObjectWidget is what's actually findable.
      await tester.pump();

      expect(find.byType(BoneRenderObjectWidget), findsOneWidget);
      expect(
        tester
            .widget<SkeletonizerScope>(find.byType(SkeletonizerScope))
            .enabled,
        isTrue,
      );
    },
  );

  testWidgets(
    'falls back to the placeholder when the network image fails to load '
    '(no network access in the test environment)',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(imageUrl: 'https://example.test/product.jpg'),
      );

      await tester.pump();

      // Let the (inevitably failing, since tests have no real network)
      // request resolve to its errorWidget. Not pumpAndSettle(): the
      // shimmer's animation repeats forever by design and would never let
      // pumpAndSettle's "no more frames scheduled" wait return.
      await tester.pump(const Duration(seconds: 1));

      // The visible placeholder asset is what actually matters here — not
      // whether cached_network_image's internal crossfade has fully
      // unmounted the old placeholder subtree yet, which is an
      // implementation detail this test shouldn't be coupled to.
      expect(find.byType(Image), findsOneWidget);
    },
  );

  testWidgets('dims and disables the toggle while isUpdating is true', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestable(isUpdating: true));
    await tester.pump();

    // Scoped to this widget's own subtree — Scaffold/MaterialApp bring in
    // their own AnimatedOpacity/IgnorePointer usages elsewhere in the tree.
    final opacityFinder = find.descendant(
      of: find.byType(ProductListItem),
      matching: find.byType(AnimatedOpacity),
    );
    expect(opacityFinder, findsOneWidget);
    expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, lessThan(1));

    final ignorePointerFinder = find.descendant(
      of: find.byType(ProductListItem),
      matching: find.byType(IgnorePointer),
    );
    expect(tester.widget<IgnorePointer>(ignorePointerFinder).ignoring, isTrue);
  });

  testWidgets('the toggle is fully visible and interactive when idle', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestable(isUpdating: false));
    await tester.pump();

    final opacityFinder = find.descendant(
      of: find.byType(ProductListItem),
      matching: find.byType(AnimatedOpacity),
    );
    expect(tester.widget<AnimatedOpacity>(opacityFinder).opacity, 1);

    final ignorePointerFinder = find.descendant(
      of: find.byType(ProductListItem),
      matching: find.byType(IgnorePointer),
    );
    expect(
      tester.widget<IgnorePointer>(ignorePointerFinder).ignoring,
      isFalse,
    );
  });
}
