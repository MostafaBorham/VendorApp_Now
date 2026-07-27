import '../../domain/constants/complaint_status.dart';
import '../../domain/constants/complaint_submission_type.dart';
import '../../domain/models/vendor_complaint.dart';

class VendorComplaintPayloadMapper {
  static VendorComplaint fromMap(Map<String, dynamic> json) {
    final rawType = json['type'];
    final rawStatus = json['status'];
    return VendorComplaint(
      id: _toInt(json['id']),
      reference: json['reference'] is String ? json['reference'] as String : '',
      type: ComplaintSubmissionTypeApiValue.fromApiValue(
        rawType is String ? rawType : null,
      ),
      message: json['message'] is String ? json['message'] as String : '',
      status: ComplaintStatusApiValue.fromApiValue(
        rawStatus is String ? rawStatus : null,
      ),
      adminNote:
          json['admin_note'] is String &&
              (json['admin_note'] as String).trim().isNotEmpty
          ? json['admin_note'] as String
          : null,
      createdAt: _toDateTime(json['created_at']),
    );
  }

  static int _toInt(Object? raw) {
    if (raw is int) return raw;
    return int.tryParse('$raw') ?? 0;
  }

  static DateTime? _toDateTime(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }
}
