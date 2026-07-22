import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/l10n/local.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';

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
        onTap: () {},
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.suggestionsIcon,
        title: context.translate.suggestionsTitle,
        subtitle: context.translate.moreSuggestionsSubtitle,
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.suggestionsScreen),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.helpIcon,
        title: context.translate.helpCenterTitle,
        subtitle: context.translate.moreHelpCenterSubtitle,
        onTap: () =>
            Navigator.of(context).pushNamed(AppRoutes.helpCenterScreen),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.languageIcon,
        title: context.translate.languageTitle,
        subtitle: context.translate.moreLanguageSubtitle,
        trailingValue:
            ref
                .watch(appLocalizationProvider)
                .requireValue
                .isEnglishLangSelected
            ? context.translate.settingsLanguageEnglish
            : context.translate.settingsLanguageArabic,
        onTap: () => showLanguageBottomSheet(context),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.logoutIcon,
        title: context.translate.moreLogout,
        subtitle: context.translate.moreLogoutSubtitle,
        isDestructive: true,
        onTap: () => _handleLogout(context),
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

  Future<void> _handleLogout(BuildContext context) async {
    final repository = VendorAuthRepository();

    try {
      await repository.logout();

      if (!context.mounted) {
        return;
      }

      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.loginScreen, (route) => false);
    } finally {
      repository.dispose();
    }
  }
}
