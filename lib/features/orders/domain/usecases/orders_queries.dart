import 'package:nowdelivery_vendor_app/core/value_objects.dart';

class FetchOrdersLogPageQuery {
  const FetchOrdersLogPageQuery({required this.page});

  final int page;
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
