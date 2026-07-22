import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/vendor_complaints_repository.dart';
import '../../domain/constants/complaint_submission_type.dart';
import '../widgets/suggestion_form_provider.dart';

final vendorComplaintsRepositoryProvider = Provider<VendorComplaintsRepository>(
  (ref) {
    final repository = VendorComplaintsRepository();
    ref.onDispose(repository.dispose);
    return repository;
  },
);

class ComplaintSubmissionNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> submit(SuggestionForm form) async {
    state = const AsyncLoading();

    state = await AsyncValue.guard(() async {
      await ref
          .read(vendorComplaintsRepositoryProvider)
          .submit(
            name: form.name,
            phone: form.mobile,
            email: form.email,
            type: vendorDefaultSubmissionType.apiValue,
            message: form.message,
          );
    });
  }
}

final complaintSubmissionProvider =
    AsyncNotifierProvider.autoDispose<ComplaintSubmissionNotifier, void>(
      ComplaintSubmissionNotifier.new,
    );
