import 'package:nowdelivery_vendor_app/core/mappers/json_coerce.dart';

import '../../domain/constants/complaint_status.dart';
import '../../domain/constants/complaint_submission_type.dart';
import '../../domain/entities/vendor_complaint.dart';

class VendorComplaintPayloadMapper {
  static VendorComplaint fromMap(Map<String, dynamic> json) {
    final rawType = json['type'];
    final rawStatus = json['status'];
    return VendorComplaint(
      id: coerceInt(json['id']),
      reference: coerceString(json['reference']),
      type: ComplaintSubmissionTypeApiValue.fromApiValue(
        rawType is String ? rawType : null,
      ),
      message: coerceString(json['message']),
      status: ComplaintStatusApiValue.fromApiValue(
        rawStatus is String ? rawStatus : null,
      ),
      adminNote:
          json['admin_note'] is String &&
              (json['admin_note'] as String).trim().isNotEmpty
          ? json['admin_note'] as String
          : null,
      createdAt: coerceDateTime(json['created_at']),
    );
  }
}
