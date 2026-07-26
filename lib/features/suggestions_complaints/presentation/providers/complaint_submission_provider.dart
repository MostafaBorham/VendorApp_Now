import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/application/complaints_providers.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/application/complaints_queries.dart';

import '../../domain/constants/complaint_submission_type.dart';
import '../widgets/suggestion_form_provider.dart';

final vendorComplaintsRepositoryProvider = complaintsRepositoryProvider;

class ComplaintSubmissionNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> submit(SuggestionForm form) async {
    state = const AsyncLoading();

    final result = await ref
        .read(submitVendorComplaintUseCaseProvider)
        .call(
          SubmitVendorComplaintCommand(
            name: form.name,
            phone: SaudiPhoneNumber.parse(form.mobile),
            email: EmailAddress.parse(form.email),
            type: form.type.apiValue,
            message: form.message,
          ),
        );

    if (!ref.mounted) {
      return;
    }

    state = result.when(
      success: (_) => const AsyncData(null),
      failure: (failure) => AsyncValue.error(failure, StackTrace.current),
    );
  }
}

final complaintSubmissionProvider =
    AsyncNotifierProvider.autoDispose<ComplaintSubmissionNotifier, void>(
      ComplaintSubmissionNotifier.new,
    );
