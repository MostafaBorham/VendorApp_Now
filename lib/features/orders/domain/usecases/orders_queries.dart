import 'package:nowdelivery_vendor_app/core/value_objects.dart';

class FetchOrdersLogPageQuery {
  const FetchOrdersLogPageQuery({required this.page});

  final int page;
}

class FetchInProgressOrdersPageQuery {
  const FetchInProgressOrdersPageQuery({required this.page, this.perPage});

  final int page;
  final int? perPage;
}

class FetchOrderQuery {
  const FetchOrderQuery({required this.orderId});

  final OrderId orderId;
}

class FetchOrderTimelineQuery {
  const FetchOrderTimelineQuery({required this.orderId});

  final OrderId orderId;
}

class UpdateOrderStatusCommand {
  const UpdateOrderStatusCommand({required this.orderId, this.reason});

  final OrderId orderId;
  final String? reason;
}
