import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/route/app_navigation.dart';

class ActionToast {
  const ActionToast._();

  static void show(
    BuildContext context,
    String message, {
    SnackBarBehavior behavior = SnackBarBehavior.floating,
  }) {
    final messenger =
        ScaffoldMessenger.maybeOf(context) ??
        rootScaffoldMessengerKey.currentState;
    _showOnMessenger(messenger, message, behavior: behavior);
  }

  static void showGlobal(
    String message, {
    SnackBarBehavior behavior = SnackBarBehavior.floating,
  }) {
    _showOnMessenger(
      rootScaffoldMessengerKey.currentState,
      message,
      behavior: behavior,
    );
  }

  static void _showOnMessenger(
    ScaffoldMessengerState? messenger,
    String message, {
    required SnackBarBehavior behavior,
  }) {
    final trimmed = message.trim();
    if (messenger == null || trimmed.isEmpty) {
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(trimmed), behavior: behavior));
  }
}
