/// A single status-change row from `GET /vendor/orders/{id}/timeline`
/// (`OrderTimelineDTO` on the backend) — one order status the order actually
/// reached, and when.
class OrderTimelineEntry {
  const OrderTimelineEntry({required this.status, required this.occurredAt});

  /// The backend's raw status string (`pending`, `accepted`, `preparing`,
  /// `ready`, `on_the_way`, `delivered`, `cancelled`, `rejected`).
  final String status;

  final DateTime? occurredAt;

  factory OrderTimelineEntry.fromJson(Map<String, dynamic> json) {
    return OrderTimelineEntry(
      status: json['status'] is String ? json['status'] as String : '',
      // The backend serializes OrderTimelineDTO's public properties as-is
      // (camelCase), unlike the rest of this API's snake_case resources.
      occurredAt: _toDateTime(json['createdAt']),
    );
  }
}

DateTime? _toDateTime(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}
