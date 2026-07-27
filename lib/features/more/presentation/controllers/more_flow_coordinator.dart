import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/faq/presentation/pages/faq_screen.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/models/legal_document_content.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/presentation/pages/legal_document_screen.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/controllers/more_logout_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/language_bottom_sheet.dart';
import 'package:nowdelivery_vendor_app/features/profile/presentation/pages/profile_screen.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/pages/my_submissions_screen.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/pages/support_tickets_screen.dart';

class MoreFlowCoordinator {
  const MoreFlowCoordinator({
    required this.navigator,
    required this.logoutCoordinator,
  });

  final AppNavigator navigator;
  final MoreLogoutCoordinator logoutCoordinator;

  Future<void> openProfile(BuildContext context) {
    return navigator.pushPage<void>(context, (_) => const ProfileScreen());
  }

  Future<void> openSuggestions(BuildContext context) {
    return navigator.pushNamed<void>(context, AppRoutes.suggestionsScreen);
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
