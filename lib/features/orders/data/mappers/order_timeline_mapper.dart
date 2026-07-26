import '../../domain/models/order_timeline_entry.dart';

class OrderTimelineMapper {
  static OrderTimelineEntry fromMap(Map<String, dynamic> json) {
    return OrderTimelineEntry(
      status: json['status'] is String ? json['status'] as String : '',
      occurredAt: _toDateTime(json['createdAt']),
    );
  }

  static DateTime? _toDateTime(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}
