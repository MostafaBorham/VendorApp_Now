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
}
