import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';

import '../../domain/models/order_timeline_entry.dart';

class OrderTimelineMapper {
  static OrderTimelineEntry fromMap(Map<String, dynamic> json) {
    return OrderTimelineEntry(
      status: coerceString(json['status']),
      occurredAt: coerceDateTime(json['createdAt']),
    );
  }
}
