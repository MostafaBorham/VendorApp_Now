import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';

import 'profile_field.dart';
import 'profile_phone_field.dart';

/// Section: the edit-profile form — username, phone, email, country and city.
///
/// Username and phone are editable ([TextFormField]), backed by controllers
/// the parent screen owns (so it can seed them from the fetched profile and
/// read their text back on Save); email, country and city are shown disabled
/// (grey) to match the design — the backend doesn't support editing any of
/// the three from this simple form (email isn't collected by this screen at
/// all, "country" has no backend representation for a Saudi-only app, and
/// city is only ever changeable via a separate admin-approval flow).
class ProfileEditForm extends StatelessWidget {
  const ProfileEditForm({
    super.key,
    required this.usernameController,
    required this.phoneController,
    required this.email,
    required this.cityLabel,
  });

  final TextEditingController usernameController;
  final TextEditingController phoneController;
  final String email;
  final String cityLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.translate;
    return Column(
      children: [
        ProfileField(
          label: t.profileUsernameLabel,
          controller: usernameController,
          iconAsset: AppSvgIcons.profileUsernameFieldIcon,
        ),
        const Gap(16),
        ProfilePhoneField(
          label: t.profilePhoneLabel,
          controller: phoneController,
        ),
        const Gap(16),
        ProfileField(
          label: t.profileEmailLabel,
          value: email,
          iconAsset: AppSvgIcons.profileEmailFieldIcon,
          enabled: false,
        ),
        const Gap(16),
        ProfileField(
          label: t.profileCountryLabel,
          value: t.profileCountrySaudiArabia,
          iconAsset: AppSvgIcons.profileCountryFieldIcon,
          enabled: false,
        ),
        const Gap(16),
        ProfileField(
          label: t.profileCityLabel,
          value: cityLabel,
          iconAsset: AppSvgIcons.profileCityFieldIcon,
          enabled: false,
        ),
      ],
    );
  }
}
