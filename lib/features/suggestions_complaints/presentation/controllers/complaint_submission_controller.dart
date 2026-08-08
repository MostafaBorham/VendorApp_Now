import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/presentation/providers/async_command_notifier.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/application/complaints_providers.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/usecases/complaints_queries.dart';

import '../../domain/constants/complaint_submission_type.dart';
import '../controllers/suggestion_form_controller.dart';

final vendorComplaintsRepositoryProvider = complaintsRepositoryProvider;

class ComplaintSubmissionNotifier extends AsyncCommandNotifier {
  Future<void> submit(SuggestionForm form) async {
    await executeCommand(
      () => ref
          .read(submitVendorComplaintUseCaseProvider)
          .call(
            SubmitVendorComplaintCommand(
              name: form.name,
              phone: SaudiPhoneNumber.parse(form.mobile),
              email: EmailAddress.parse(form.email),
              type: form.type.apiValue,
              message: form.message,
            ),
          ),
    );
  }
}

final complaintSubmissionProvider =
    AsyncNotifierProvider.autoDispose<ComplaintSubmissionNotifier, void>(
      ComplaintSubmissionNotifier.new,
    );
