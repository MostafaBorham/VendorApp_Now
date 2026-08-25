import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';

class NotificationsErrorState extends StatelessWidget {
  const NotificationsErrorState({
    super.key,
    required this.isNetworkError,
    required this.onRetry,
  });

  final bool isNetworkError;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = isNetworkError
        ? context.translate.notificationsErrorNetwork
        : context.translate.notificationsErrorLoad;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: AsyncContentMessageState(message: message, onRetry: onRetry),
      ),
    );
  }
}
