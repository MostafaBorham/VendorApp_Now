import 'package:flutter/widgets.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

import '../../domain/constants/complaint_status.dart';
import '../../domain/constants/complaint_submission_type.dart';

/// Localized display labels for the complaint enums. These live in the
/// presentation layer because they depend on [BuildContext] and localization —
/// the domain enums themselves stay pure Dart.
extension ComplaintStatusLabel on ComplaintStatus {
  String label(BuildContext context) => switch (this) {
    ComplaintStatus.newSubmission => context.translate.submissionStatusNew,
    ComplaintStatus.inReview => context.translate.submissionStatusInReview,
    ComplaintStatus.resolved => context.translate.submissionStatusResolved,
  };
}

extension ComplaintSubmissionTypeLabel on ComplaintSubmissionType {
  String label(BuildContext context) => switch (this) {
    ComplaintSubmissionType.suggestion =>
      context.translate.suggestionTypeSuggestion,
    ComplaintSubmissionType.complaint =>
      context.translate.suggestionTypeComplaint,
  };
}
