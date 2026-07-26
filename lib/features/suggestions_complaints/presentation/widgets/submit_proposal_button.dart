import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

import '../../domain/exceptions/vendor_complaints_exception.dart';
import '../providers/complaint_submission_provider.dart';
import 'suggestion_form_provider.dart';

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

String _errorMessage(BuildContext context, Object? error) {
  if (error is AppFailure) {
    if (error.isNetworkFailure) {
      return context.translate.suggestionsSubmitFailedNetwork;
    }

    if (error.hasMessage) {
      return error.message!;
    }

    return context.translate.suggestionsSubmitFailed;
  }

  if (error is! VendorComplaintsException) {
    return context.translate.suggestionsSubmitFailed;
  }

  if (error.isNetworkFailure) {
    return context.translate.suggestionsSubmitFailedNetwork;
  }

  return error.hasMessage
      ? error.message!
      : context.translate.suggestionsSubmitFailed;
}
