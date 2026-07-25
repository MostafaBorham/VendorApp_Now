import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

import 'profile_field.dart';
import 'profile_phone_field.dart';

/// Section: the edit-profile form — username, phone, email, country and city.
///
/// Username and phone are editable ([TextFormField]); email, country and city
/// are shown disabled (grey) to match the design. Initial values are the
/// design's sample data; wire them and saving to the vendor profile source when
/// integrating.
class ProfileEditForm extends StatefulWidget {
  const ProfileEditForm({super.key});

  @override
  State<ProfileEditForm> createState() => _ProfileEditFormState();
}

class _ProfileEditFormState extends State<ProfileEditForm> {
  final _usernameController = TextEditingController(text: 'أحمد حسام');
  final _phoneController = TextEditingController(text: '57 015 1516');

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.translate;
    return Column(
      children: [
        ProfileField(
          label: t.profileUsernameLabel,
          controller: _usernameController,
          iconAsset: AppSvgIcons.profileUsernameFieldIcon,
        ),
        const Gap(16),
        ProfilePhoneField(
          label: t.profilePhoneLabel,
          controller: _phoneController,
        ),
        const Gap(16),
        ProfileField(
          label: t.profileEmailLabel,
          value: 'uiux@ahmedsaudi.com',
          iconAsset: AppSvgIcons.profileEmailFieldIcon,
          enabled: false,
        ),
        const Gap(16),
        ProfileField(
          label: t.profileCountryLabel,
          value: 'السعودية',
          iconAsset: AppSvgIcons.profileCountryFieldIcon,
          enabled: false,
        ),
        const Gap(16),
        ProfileField(
          label: t.profileCityLabel,
          value: 'الرياض',
          iconAsset: AppSvgIcons.profileCityFieldIcon,
          enabled: false,
        ),
      ],
    );
  }
}
