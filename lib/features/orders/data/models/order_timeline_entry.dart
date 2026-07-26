class OrderTimelineEntry {
  const OrderTimelineEntry({required this.status, required this.occurredAt});

  final String status;

  final DateTime? occurredAt;

  factory OrderTimelineEntry.fromJson(Map<String, dynamic> json) {
    return OrderTimelineEntry(
      status: json['status'] is String ? json['status'] as String : '',
      occurredAt: _toDateTime(json['createdAt']),
    );
  }
}

DateTime? _toDateTime(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}
