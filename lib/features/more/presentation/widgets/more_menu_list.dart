import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/constants/enums.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/l10n/local.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/models/legal_document_content.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/controllers/more_flow_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/controllers/more_flow_providers.dart';

import 'more_menu_tile.dart';

class MoreMenuList extends ConsumerWidget {
  const MoreMenuList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coordinator = ref.read(moreFlowCoordinatorProvider);
    final tiles = _buildTiles(context, ref, coordinator);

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

  List<Widget> _buildTiles(
    BuildContext context,
    WidgetRef ref,
    MoreFlowCoordinator coordinator,
  ) {
    return [
      MoreMenuTile(
        iconAsset: AppSvgIcons.profileIcon,
        title: context.translate.moreProfileTitle,
        subtitle: context.translate.moreProfileSubtitle,
        onTap: () => coordinator.openProfile(context),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.suggestionsIcon,
        title: context.translate.suggestionsTitle,
        subtitle: context.translate.moreSuggestionsSubtitle,
        onTap: () => coordinator.openSuggestions(context),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.suggestionsIcon,
        title: context.translate.mySubmissionsTitle,
        subtitle: context.translate.moreMySubmissionsSubtitle,
        onTap: () => coordinator.openMySubmissions(context),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.privacyIcon,
        title: context.translate.privacyPolicyTitle,
        subtitle: context.translate.privacyPolicyDesc,
        onTap: () => coordinator.openLegalDocument(
          context,
          title: context.translate.privacyPolicyTitle,
          kind: LegalDocumentKind.privacy,
        ),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.termsIcon,
        title: context.translate.termsConditionsTitle,
        subtitle: context.translate.termsConditionsDesc,
        onTap: () => coordinator.openLegalDocument(
          context,
          title: context.translate.termsConditionsTitle,
          kind: LegalDocumentKind.terms,
        ),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.faqIcon,
        title: context.translate.faqTitle,
        subtitle: context.translate.faqSubtitle,
        onTap: () => coordinator.openFaq(context),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.supportTicketIcon,
        title: context.translate.helpSupportTicketsTitle,
        subtitle: context.translate.helpSupportTicketsDesc,
        onTap: () => coordinator.openSupportTickets(context),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.languageIcon,
        title: context.translate.languageTitle,
        subtitle: context.translate.moreLanguageSubtitle,
        trailingValue:
            ref.watch(
                  appLocalizationProvider.select((state) => state.value?.lang),
                ) ==
                AppLanguages.ar
            ? context.translate.settingsLanguageArabic
            : context.translate.settingsLanguageEnglish,
        onTap: () => coordinator.showLanguageSheet(context),
      ),
      MoreMenuTile(
        iconAsset: AppSvgIcons.logoutIcon,
        title: context.translate.moreLogout,
        subtitle: context.translate.moreLogoutSubtitle,
        isDestructive: true,
        onTap: () => coordinator.logout(context),
      ),
    ];
  }
}
