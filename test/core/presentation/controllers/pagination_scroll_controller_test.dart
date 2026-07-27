import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/pagination_scroll_controller.dart';

void main() {
  testWidgets('triggers loadMore when scrolling near the list end', (
    tester,
  ) async {
    var loadMoreCalls = 0;
    final controller = PaginationScrollController(
      loadMoreThreshold: 40,
      onLoadMore: () => loadMoreCalls++,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView.builder(
            controller: controller.scrollController,
            itemCount: 40,
            itemBuilder: (_, index) => SizedBox(
              height: 50,
              child: Text('Item $index'),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.text('Item 0'), const Offset(0, -1800));
    await tester.pump();

    expect(loadMoreCalls, greaterThan(0));
  });
}
