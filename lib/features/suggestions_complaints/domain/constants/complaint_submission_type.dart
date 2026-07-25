import 'package:flutter/widgets.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

enum ComplaintSubmissionType { complaint, suggestion }

extension ComplaintSubmissionTypeApiValue on ComplaintSubmissionType {
  String get apiValue => name;

  /// The backend's raw `type` string, as returned on a fetched complaint —
  /// the inverse of [apiValue]. Falls back to the default rather than
  /// throwing on a value this build doesn't recognize yet.
  static ComplaintSubmissionType fromApiValue(String? value) {
    return ComplaintSubmissionType.values.firstWhere(
      (type) => type.apiValue == value,
      orElse: () => vendorDefaultSubmissionType,
    );
  }

  String label(BuildContext context) => switch (this) {
    ComplaintSubmissionType.suggestion => context.translate.suggestionTypeSuggestion,
    ComplaintSubmissionType.complaint => context.translate.suggestionTypeComplaint,
  };
}

const vendorDefaultSubmissionType = ComplaintSubmissionType.suggestion;
