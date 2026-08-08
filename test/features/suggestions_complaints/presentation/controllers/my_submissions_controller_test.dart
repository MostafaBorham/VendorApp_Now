import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/constants/complaint_status.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/constants/complaint_submission_type.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/contracts/vendor_complaints_repository.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/models/vendor_complaint.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/models/vendor_complaints_page.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/usecases/complaints_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/controllers/my_submissions_controller.dart';

class _FakeVendorComplaintsRepository
    implements VendorComplaintsRepositoryContract {
  Completer<VendorComplaintsPage>? fetchCompleter;

  @override
  Future<VendorComplaintsPage> fetchMySubmissionsPage({
    required int page,
    int perPage = 20,
  }) {
    return fetchCompleter!.future;
  }

  @override
  Future<void> submit({
    required String name,
    required String phone,
    required String email,
    required String type,
    required String message,
  }) async {}
}

VendorComplaint _submission() {
  return VendorComplaint(
    id: 1,
    reference: 'CMP-1',
    type: ComplaintSubmissionType.suggestion,
    message: 'Test',
    status: ComplaintStatus.newSubmission,
    adminNote: null,
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  test('ignores in-flight load completion after dispose', () async {
    final repository = _FakeVendorComplaintsRepository()
      ..fetchCompleter = Completer<VendorComplaintsPage>();
    final controller = MySubmissionsController(
      fetchComplaintsPage: FetchVendorComplaintsPageUseCase(repository),
      loadMoreFailedMessage: 'Load more failed',
      onMessage: (_) {},
    );
    var notifications = 0;
    controller.addListener(() => notifications++);

    final loadFuture = controller.loadSubmissions();
    expect(notifications, 1);

    controller.dispose();
    repository.fetchCompleter!.complete(
      VendorComplaintsPage(submissions: [_submission()], hasMore: false),
    );

    await loadFuture;
    expect(notifications, 1);
  });
}
