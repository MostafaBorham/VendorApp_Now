import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/l10n/local.dart';
import 'package:nowdelivery_vendor_app/core/route/app_navigation.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/models/legal_document_content.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/faq/presentation/pages/faq_screen.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/presentation/pages/legal_document_screen.dart';
import 'package:nowdelivery_vendor_app/features/profile/presentation/pages/profile_screen.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/pages/my_submissions_screen.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/pages/support_tickets_screen.dart';

import 'language_bottom_sheet.dart';
import 'more_menu_tile.dart';

/// Section: the settings/menu list on the More screen.
///
/// Renders the account-management rows (Profile, Suggestions & Complaints,
/// Help Center, Language and Log Out) separated by thin dividers. Watches
/// [languageProvider] so the Language row mirrors the selected language.
class MoreMenuList extends ConsumerWidget {
  const MoreMenuList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tiles = <Widget>[
      MoreMenuTile(
        iconAsset: AppSvgIcons.profileIcon,
        title: context.translate.moreProfileTitle,
        subtitle: context.translate.moreProfileSubtitle,
        onTap: () => _push(context, const ProfileScreen()),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.suggestionsIcon,
        title: context.translate.suggestionsTitle,
        subtitle: context.translate.moreSuggestionsSubtitle,
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.suggestionsScreen),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.suggestionsIcon,
        title: context.translate.mySubmissionsTitle,
        subtitle: context.translate.moreMySubmissionsSubtitle,
        onTap: () => _push(context, const MySubmissionsScreen()),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.privacyIcon,
        title: context.translate.privacyPolicyTitle,
        subtitle: context.translate.privacyPolicyDesc,
        onTap: () => _push(
          context,
          LegalDocumentScreen(
            title: context.translate.privacyPolicyTitle,
            kind: LegalDocumentKind.privacy,
          ),
        ),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.termsIcon,
        title: context.translate.termsConditionsTitle,
        subtitle: context.translate.termsConditionsDesc,
        onTap: () => _push(
          context,
          LegalDocumentScreen(
            title: context.translate.termsConditionsTitle,
            kind: LegalDocumentKind.terms,
          ),
        ),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.faqIcon,
        title: context.translate.faqTitle,
        subtitle: context.translate.faqSubtitle,
        onTap: () => _push(context, const FaqScreen()),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.supportTicketIcon,
        title: context.translate.helpSupportTicketsTitle,
        subtitle: context.translate.helpSupportTicketsDesc,
        onTap: () => _push(context, const SupportTicketsScreen()),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.languageIcon,
        title: context.translate.languageTitle,
        subtitle: context.translate.moreLanguageSubtitle,
        // Only this one flag is actually needed here — watching the whole
        // state would rebuild this row (and the rest of MoreMenuList, since
        // it lives in the same build method) on any unrelated change to it.
        trailingValue:
            ref.watch(
              appLocalizationProvider.select(
                (state) => state.value?.isEnglishLangSelected ?? true,
              ),
            )
            ? context.translate.settingsLanguageEnglish
            : context.translate.settingsLanguageArabic,
        onTap: () => showLanguageBottomSheet(context),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.logoutIcon,
        title: context.translate.moreLogout,
        subtitle: context.translate.moreLogoutSubtitle,
        isDestructive: true,
        onTap: () => _handleLogout(context, ref),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            tiles[i],
            if (i != tiles.length - 1)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.neutral200,
              ),
          ],
        ],
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.translate.moreLogoutConfirmTitle),
        content: Text(dialogContext.translate.moreLogoutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.translate.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              dialogContext.translate.moreLogout,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    String? failureMessage;

    try {
      final result = await ref.read(logoutVendorUseCaseProvider).call();
      final failure = result.failureOrNull;
      if (failure != null) {
        if (!context.mounted) {
          return;
        }
        failureMessage = context.translate.moreLogoutFailedMessage;
        CrashReporter.recordError(
          failure,
          StackTrace.current,
          reason: 'MoreMenuList._handleLogout',
        );
      }
    } catch (error, stack) {
      // `logout()` already clears the local session in its own `finally`
      // regardless of what this catches, so local logout is authoritative
      // even here — but the vendor still deserves to know the remote call
      // itself failed, and this must never be silently swallowed, or the
      // routine "log out" action can crash with no recovery path.
      CrashReporter.recordError(
        error,
        stack,
        reason: 'MoreMenuList._handleLogout',
      );
      if (context.mounted) {
        failureMessage = context.translate.moreLogoutFailedMessage;
      }
    }

    if (!context.mounted) {
      return;
    }

    await ref.read(appSessionCoordinatorProvider).completeLocalLogout();

    if (!context.mounted) {
      return;
    }

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.loginScreen, (route) => false);

    if (failureMessage != null) {
      rootScaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(failureMessage)),
      );
    }
  }
}
