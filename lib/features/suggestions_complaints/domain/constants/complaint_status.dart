import 'package:flutter/widgets.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

/// The vendor-visible lifecycle of a submitted complaint/suggestion, as set
/// by support staff from the admin dashboard.
enum ComplaintStatus { newSubmission, inReview, resolved }

extension ComplaintStatusApiValue on ComplaintStatus {
  /// The backend's raw `status` string (`Domain\Enums\ComplaintStatus`).
  static ComplaintStatus fromApiValue(String? value) {
    return switch (value) {
      'in_review' => ComplaintStatus.inReview,
      'resolved' => ComplaintStatus.resolved,
      _ => ComplaintStatus.newSubmission,
    };
  }

  String label(BuildContext context) => switch (this) {
    ComplaintStatus.newSubmission => context.translate.submissionStatusNew,
    ComplaintStatus.inReview => context.translate.submissionStatusInReview,
    ComplaintStatus.resolved => context.translate.submissionStatusResolved,
  };
}
