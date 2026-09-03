import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/validation/name_validator.dart';

import 'profile_field.dart';
import 'profile_phone_field.dart';

/// Section: the edit-profile form — English/Arabic username, phone, email,
/// country and city.
///
/// The two username fields and phone are editable ([TextFormField]), backed by
/// controllers the parent screen owns (so it can seed them from the fetched
/// profile's `name_translations` and read their text back on Save); email,
/// country and city are shown disabled (grey) to match the design — the backend
/// doesn't support editing any of the three from this simple form (email isn't
/// collected by this screen at all, "country" has no backend representation for
/// a Saudi-only app, and city is only ever changeable via a separate
/// admin-approval flow).
class ProfileEditForm extends StatelessWidget {
  const ProfileEditForm({
    super.key,
    required this.usernameEnController,
    required this.usernameArController,
    required this.phoneController,
    required this.email,
  });

  final TextEditingController usernameEnController;
  final TextEditingController usernameArController;
  final TextEditingController phoneController;
  final String email;

  @override
  Widget build(BuildContext context) {
    final t = context.translate;
    return Column(
      children: [
        ProfileField(
          label: t.profileUsernameEnglishLabel,
          controller: usernameEnController,
          inputFormatters: storeNameInputFormatters,
          iconAsset: AppSvgIcons.profileUsernameFieldIcon,
        ),
        const Gap(16),
        ProfileField(
          label: t.profileUsernameArabicLabel,
          controller: usernameArController,
          inputFormatters: storeNameInputFormatters,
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
      ],
    );
  }
}
