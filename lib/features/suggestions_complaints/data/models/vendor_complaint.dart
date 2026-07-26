import '../../domain/constants/complaint_status.dart';
import '../../domain/constants/complaint_submission_type.dart';

class VendorComplaint {
  const VendorComplaint({
    required this.id,
    required this.reference,
    required this.type,
    required this.message,
    required this.status,
    required this.adminNote,
    required this.createdAt,
  });

  final int id;

  final String reference;

  final ComplaintSubmissionType type;
  final String message;
  final ComplaintStatus status;

  final String? adminNote;

  final DateTime? createdAt;

  factory VendorComplaint.fromJson(Map<String, dynamic> json) {
    return VendorComplaint(
      id: _toInt(json['id']),
      reference: json['reference'] is String ? json['reference'] as String : '',
      type: ComplaintSubmissionTypeApiValue.fromApiValue(
        json['type'] as String?,
      ),
      message: json['message'] is String ? json['message'] as String : '',
      status: ComplaintStatusApiValue.fromApiValue(json['status'] as String?),
      adminNote:
          json['admin_note'] is String &&
              (json['admin_note'] as String).trim().isNotEmpty
          ? json['admin_note'] as String
          : null,
      createdAt: _toDateTime(json['created_at']),
    );
  }
}

int _toInt(Object? raw) {
  if (raw is int) return raw;
  return int.tryParse('$raw') ?? 0;
}

DateTime? _toDateTime(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  return DateTime.tryParse(raw)?.toLocal();
}
