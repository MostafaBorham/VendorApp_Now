import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';

/// Shown in place of the submissions list when the first page fails to load.
class SubmissionsErrorState extends StatelessWidget {
  const SubmissionsErrorState({
    super.key,
    required this.isNetworkError,
    required this.onRetry,
  });

  final bool isNetworkError;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AsyncContentMessageState(
      title: context.translate.submissionsLoadErrorTitle,
      message: isNetworkError
          ? context.translate.suggestionsSubmitFailedNetwork
          : context.translate.submissionsLoadErrorMessage,
      onRetry: onRetry,
    );
  }
}
