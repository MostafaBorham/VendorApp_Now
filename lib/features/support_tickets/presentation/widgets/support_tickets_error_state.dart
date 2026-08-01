import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';

/// Centred message/retry layout shown when the ticket list fails to load.
class SupportTicketsErrorState extends StatelessWidget {
  const SupportTicketsErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AsyncContentMessageState(
      message: context.translate.supportTicketsLoadFailed,
      onRetry: onRetry,
    );
  }
}
