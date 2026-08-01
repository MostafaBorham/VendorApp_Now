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
}
