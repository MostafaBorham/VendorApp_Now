enum ComplaintSubmissionType { complaint, suggestion }

extension ComplaintSubmissionTypeApiValue on ComplaintSubmissionType {
  String get apiValue => name;

  static ComplaintSubmissionType fromApiValue(String? value) {
    return ComplaintSubmissionType.values.firstWhere(
      (type) => type.apiValue == value,
      orElse: () => vendorDefaultSubmissionType,
    );
  }
}

const vendorDefaultSubmissionType = ComplaintSubmissionType.suggestion;
