import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

import '../../domain/exceptions/vendor_complaints_exception.dart';
import '../providers/complaint_submission_provider.dart';
import 'suggestion_form_provider.dart';

/// Section: the pinned bottom action.
///
/// Stays disabled (grey) until every field is filled, then turns into the
/// green gradient button. Only watches the form's completeness so it rebuilds
/// independently of the fields.
class SubmitProposalButton extends ConsumerWidget {
  const SubmitProposalButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isComplete = ref.watch(
      suggestionFormProvider.select((form) => form.isComplete),
    );
    final submission = ref.watch(complaintSubmissionProvider);
    final isLoading = submission.isLoading;

    return PrimaryActionButton(
      label: context.translate.suggestionsSubmit,
      isEnabled: isComplete && !isLoading,
      isLoading: isLoading,
      height: 56,
      borderRadius: 12,
      fontWeight: FontWeight.w700,
      onPressed: () async {
        FocusScope.of(context).unfocus();
        final form = ref.read(suggestionFormProvider);

        if (!form.hasValidSaudiMobile) {
          _showMessage(context, context.translate.suggestionsInvalidSaudiMobile);
          return;
        }

        if (!form.hasValidEmail) {
          _showMessage(context, context.translate.commonInvalidEmail);
          return;
        }

        await ref.read(complaintSubmissionProvider.notifier).submit(form);
        // The submission may easily outlive this screen (the vendor backed
        // out while it was still in flight) — nothing below is safe to run
        // against a BuildContext that's no longer in the tree.
        if (!context.mounted) return;

        final result = ref.read(complaintSubmissionProvider);
        if (result.hasError) {
          _showMessage(context, _errorMessage(context, result.error));
          return;
        }

        ref.read(suggestionFormProvider.notifier).reset();
        ref.read(suggestionNameControllerProvider).clear();
        ref.read(suggestionMobileControllerProvider).clear();
        ref.read(suggestionEmailControllerProvider).clear();
        ref.read(suggestionMessageControllerProvider).clear();
        _showMessage(context, context.translate.suggestionsSubmitSuccess);
      },
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// A network failure never carries a presentable message (see
/// [VendorComplaintsException.message]'s doc) — it always gets the fixed,
/// localized "no internet" copy. Anything else (validation/server/unknown)
/// prefers the backend's own crafted message when one came back, falling
/// back to a generic failure message otherwise.
String _errorMessage(BuildContext context, Object? error) {
  if (error is! VendorComplaintsException) {
    return context.translate.suggestionsSubmitFailed;
  }

  if (error.isNetworkFailure) {
    return context.translate.suggestionsSubmitFailedNetwork;
  }

  return error.hasMessage ? error.message! : context.translate.suggestionsSubmitFailed;
}
