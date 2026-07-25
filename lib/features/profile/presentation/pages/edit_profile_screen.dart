import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import '../components/profile_bottom_button.dart';
import '../components/profile_edit_form.dart';
import '../components/profile_identity.dart';

/// Edit view of the vendor profile. Fields show the design's sample data;
/// wire editing/saving to the vendor profile source when integrating.
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.translate;
    return Scaffold(
      backgroundColor: AppColors.neutral100,
      appBar: CommonAppBarWithBackButton(title: t.profileEditTitle),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 12),
                child: ProfileIdentity(
                  name: 'أحمد حسام',
                  showCameraButton: true,
                  onPickPhoto: () {},
                  child: const ProfileEditForm(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: ProfileBottomButton(
                label: t.profileSaveButton,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
