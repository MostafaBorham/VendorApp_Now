import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/presentation/messaging/failure_message_resolver.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

import '../controllers/complaint_submission_controller.dart';
import '../controllers/suggestion_form_controller.dart';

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
      height: 50,
      borderRadius: 8,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      onPressed: () async {
        FocusScope.of(context).unfocus();
        final form = ref.read(suggestionFormProvider);

        if (!form.hasValidSaudiMobile) {
          _showMessage(
            context,
            context.translate.suggestionsInvalidSaudiMobile,
          );
          return;
        }

        if (!form.hasValidEmail) {
          _showMessage(context, context.translate.commonInvalidEmail);
          return;
        }

        await ref.read(complaintSubmissionProvider.notifier).submit(form);

        if (!context.mounted) return;

        final result = ref.read(complaintSubmissionProvider);
        if (result.hasError) {
          _showMessage(context, _errorMessage(context, result.error));
          return;
        }

        ref.read(suggestionFormProvider.notifier).reset();
        AppToast.showSuccess(
          context,
          context.translate.suggestionsSubmitSuccess,
        );
        Navigator.pop(context);
      },
    );
  }
}

void _showMessage(BuildContext context, String message) {
  AppToast.showError(context, message);
}

String _errorMessage(BuildContext context, Object? error) {
  return resolveFailureMessage(
    error,
    FailureMessageSet(
      genericMessage: context.translate.suggestionsSubmitFailed,
      networkMessage: context.translate.suggestionsSubmitFailedNetwork,
    ),
  );
}
