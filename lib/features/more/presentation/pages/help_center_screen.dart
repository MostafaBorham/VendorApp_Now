import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/help/help_hero_card.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/help/help_list_tile.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/help/legal_content.dart';
import 'legal_document_screen.dart';
import 'support_tickets_screen.dart';

/// Help Center landing screen: a green hero banner over links to Support
/// Tickets, the Privacy Policy and the Terms & Conditions.
class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.helpCenterTitle,
      ),
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HelpHeroCard(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  HelpListTile(
                    title: context.translate.helpSupportTicketsTitle,
                    subtitle: context.translate.helpSupportTicketsDesc,
                    onTap: () => _push(context, const SupportTicketsScreen()),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.neutral200,
                  ),
                  HelpListTile(
                    title: context.translate.privacyPolicyTitle,
                    subtitle: context.translate.privacyPolicyDesc,
                    onTap: () => _push(
                      context,
                      LegalDocumentScreen(
                        title: context.translate.privacyPolicyTitle,
                        sections: privacyPolicySections,
                      ),
                    ),
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.neutral200,
                  ),
                  HelpListTile(
                    title: context.translate.termsConditionsTitle,
                    subtitle: context.translate.termsConditionsDesc,
                    onTap: () => _push(
                      context,
                      LegalDocumentScreen(
                        title: context.translate.termsConditionsTitle,
                        sections: termsAndConditionsSections,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
