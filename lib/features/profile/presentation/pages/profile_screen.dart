import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import '../components/profile_bottom_button.dart';
import '../components/profile_identity.dart';
import '../components/profile_info_card.dart';
import '../components/profile_info_row.dart';
import 'edit_profile_screen.dart';

/// Read-only view of the vendor profile. Values are the design's sample data;
/// wire them to the vendor profile source when integrating.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.translate;
    return Scaffold(
      backgroundColor: AppColors.neutral100,
      appBar: CommonAppBarWithBackButton(title: t.moreProfileTitle),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 12),
                child: ProfileIdentity(
                  name: 'أحمد حسام',
                  child: ProfileInfoCard(
                    rows: [
                      ProfileInfoRow(
                        label: t.profileUsernameLabel,
                        value: 'أحمد حسام',
                      ),
                      ProfileInfoRow(
                        label: t.profilePhoneLabel,
                        value: '0570747516',
                      ),
                      ProfileInfoRow(
                        label: t.profileEmailLabel,
                        value: 'uiux@ahmedsaudi.com',
                      ),
                      ProfileInfoRow(
                        label: t.profileCountryLabel,
                        value: 'السعودية',
                      ),
                      ProfileInfoRow(
                        label: t.profileCityLabel,
                        value: 'الرياض',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: ProfileBottomButton(
                label: t.profileEditTitle,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const EditProfileScreen(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
