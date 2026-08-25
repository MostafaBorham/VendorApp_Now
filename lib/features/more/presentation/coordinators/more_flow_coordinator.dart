import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/faq/presentation/screens/faq_screen.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/presentation/legal_document_kind.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/presentation/screens/legal_document_screen.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/coordinators/more_logout_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/language_bottom_sheet.dart';
import 'package:nowdelivery_vendor_app/features/notifications/di/notifications_providers.dart';
import 'package:nowdelivery_vendor_app/features/notifications/presentation/screens/notification_preferences_screen.dart';
import 'package:nowdelivery_vendor_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:nowdelivery_vendor_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/screens/my_submissions_screen.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/screens/support_tickets_screen.dart';

class MoreFlowCoordinator {
  const MoreFlowCoordinator({
    required this.ref,
    required this.navigator,
    required this.logoutCoordinator,
  });

  final Ref ref;
  final AppNavigator navigator;
  final MoreLogoutCoordinator logoutCoordinator;

  Future<void> openProfile(BuildContext context) {
    return navigator.pushPage<void>(context, (_) => const ProfileScreen());
  }

  Future<void> openMySubmissions(BuildContext context) {
    return navigator.pushPage<void>(
      context,
      (_) => const MySubmissionsScreen(),
    );
  }

  Future<void> openLegalDocument(
    BuildContext context, {
    required String title,
    required LegalDocumentKind kind,
  }) {
    return navigator.pushPage<void>(
      context,
      (_) => LegalDocumentScreen(title: title, kind: kind),
    );
  }

  Future<void> openFaq(BuildContext context) {
    return navigator.pushPage<void>(context, (_) => const FaqScreen());
  }

  Future<void> openSupportTickets(BuildContext context) {
    return navigator.pushPage<void>(
      context,
      (_) => const SupportTicketsScreen(),
    );
  }

  Future<void> openNotifications(BuildContext context) {
    return navigator.pushPage<void>(
      context,
      (_) => const NotificationsScreen(),
    );
  }

  Future<void> openNotificationPreferences(BuildContext context) {
    return navigator.pushPage<void>(
      context,
      (_) => const NotificationPreferencesScreen(),
    );
  }

  Future<void> showLanguageSheet(BuildContext context) {
    return showLanguageBottomSheet(context);
  }

  Future<bool> confirmLogout(BuildContext context) async {
    final t = context.translate;
    final confirmed = await navigator.showDialogBox<bool>(
      context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t.moreLogoutConfirmTitle),
        content: Text(t.moreLogoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => navigator.pop(dialogContext, false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => navigator.pop(dialogContext, true),
            child: Text(
              t.moreLogout,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    return confirmed ?? false;
  }

  Future<void> logout(BuildContext context) async {
    final logoutFailedMessage = context.translate.moreLogoutFailedMessage;
    final confirmed = await confirmLogout(context);
    if (!confirmed || !context.mounted) {
      return;
    }

    final polling = ref.read(
      notificationsUnreadCounterServiceProvider.notifier,
    );
    polling.stopPolling();
    polling.reset();

    final registrar = ref.read(notificationDeviceTokenRegistrarProvider);
    unawaited(registrar.unregisterToken(null));

    final outcome = await logoutCoordinator.execute();
    if (!context.mounted) {
      return;
    }

    await navigator.pushNamedAndRemoveUntil<void>(
      context,
      AppRoutes.loginScreen,
      (route) => false,
    );

    if (outcome.shouldShowRemoteFailureMessage) {
      navigator.showGlobalSnackBar(
        SnackBar(content: Text(logoutFailedMessage)),
      );
    }
  }
}
