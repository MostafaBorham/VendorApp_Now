import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';

/// Shared error state for `vendorProfileDetailsProvider` failures — the same
/// server-vs-generic error classification used by both the view and edit
/// profile screens.
class ProfileLoadErrorState extends StatelessWidget {
  const ProfileLoadErrorState({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.translate;
    final AppFailure? appFailure = error is AppFailure
        ? error as AppFailure
        : null;
    final isServerFailure =
        appFailure?.isServerFailure == true ||
        (error is VendorAuthException &&
            (error as VendorAuthException).isServerFailure);

    return AsyncContentMessageState(
      title: t.profileLoadErrorTitle,
      message: isServerFailure
          ? t.profileServerErrorMessage
          : t.profileLoadErrorMessage,
      onRetry: onRetry,
    );
  }
}
