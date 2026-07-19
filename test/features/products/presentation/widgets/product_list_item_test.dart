import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/products/presentation/widgets/product_list_item.dart';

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
    'falls back to the placeholder when the network image fails to load '
    '(no network access in the test environment)',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(imageUrl: 'https://example.test/product.jpg'),
      );

      // First frame: the cached_network_image request is in flight and
      // hasn't failed yet, so the shimmer placeholder box is showing.
      await tester.pump();

      // Let the (inevitably failing, since tests have no real network)
      // request resolve to its errorWidget. Not pumpAndSettle(): the
      // shimmer's pulse animation repeats forever by design and would
      // never let pumpAndSettle's "no more frames scheduled" wait return.
      await tester.pump(const Duration(seconds: 1));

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
