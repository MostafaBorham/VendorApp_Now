import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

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
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(context.translate.suggestionsInvalidSaudiMobile),
              ),
            );
          return;
        }

        if (form.email.trim().isEmpty) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(context.translate.suggestionsEmailRequired),
              ),
            );
          return;
        }

        if (!form.hasValidEmail) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(context.translate.commonInvalidEmail)),
            );
          return;
        }

        await ref.read(complaintSubmissionProvider.notifier).submit(form);

        final result = ref.read(complaintSubmissionProvider);
        if (result.hasError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(context.translate.suggestionsSubmitFailed),
              ),
            );
          return;
        }

        ref.read(suggestionFormProvider.notifier).reset();
        ref.read(suggestionNameControllerProvider).clear();
        ref.read(suggestionMobileControllerProvider).clear();
        ref.read(suggestionEmailControllerProvider).clear();
        ref.read(suggestionMessageControllerProvider).clear();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.translate.suggestionsSubmitSuccess)),
          );
      },
    );
  }
}
