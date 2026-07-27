import 'package:flutter/widgets.dart';

class PaginationScrollController {
  PaginationScrollController({
    this.loadMoreThreshold = 300,
    required this.onLoadMore,
  }) {
    scrollController.addListener(_handleScroll);
  }

  final double loadMoreThreshold;
  final VoidCallback onLoadMore;
  final ScrollController scrollController = ScrollController();

  void _handleScroll() {
    if (!scrollController.hasClients) {
      return;
    }

    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - loadMoreThreshold) {
      onLoadMore();
    }
  }

  void dispose() {
    scrollController.removeListener(_handleScroll);
    scrollController.dispose();
  }
}
