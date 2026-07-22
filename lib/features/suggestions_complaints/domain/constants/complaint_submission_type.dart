enum ComplaintSubmissionType { complaint, suggestion }

extension ComplaintSubmissionTypeApiValue on ComplaintSubmissionType {
  String get apiValue => name;
}

const vendorDefaultSubmissionType = ComplaintSubmissionType.suggestion;
