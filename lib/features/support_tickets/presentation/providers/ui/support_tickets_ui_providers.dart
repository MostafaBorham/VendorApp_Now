import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/debounced_text_query_controller.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/pagination_scroll_controller.dart';

import '../support_tickets_provider.dart';

const double supportTicketsLoadMoreThreshold = 300;

final supportTicketsSearchControllerProvider =
    Provider.autoDispose<DebouncedTextQueryController>((ref) {
      final controller = DebouncedTextQueryController(
        onQueryChanged: (query) {
          ref.read(supportTicketsProvider.notifier).updateSearch(query);
        },
      );
      ref.onDispose(controller.dispose);
      return controller;
    });

final supportTicketsPaginationControllerProvider =
    Provider.autoDispose<PaginationScrollController>((ref) {
      final controller = PaginationScrollController(
        loadMoreThreshold: supportTicketsLoadMoreThreshold,
        onLoadMore: () => ref.read(supportTicketsProvider.notifier).loadMore(),
      );
      ref.onDispose(controller.dispose);
      return controller;
    });

final ticketChatRefreshControllerProvider =
    Provider.autoDispose<ValueNotifier<bool>>((ref) {
      final controller = ValueNotifier<bool>(false);
      ref.onDispose(controller.dispose);
      return controller;
    });
