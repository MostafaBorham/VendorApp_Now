import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// The editable phone-number field on the edit-profile form: a number
/// [TextFormField] beside a fixed "+966" indicator. Laid out left-to-right
/// since the number and dial code are inherently LTR.
///
/// This used to be a full `CountryCodePicker` (flag + dropdown), but the
/// backend's `PUT /vendor/profile` takes `phone` as a bare string with no
/// country-code concept at all — nothing here is a Saudi-only app ever
/// sends anything but a Saudi number to, and picking a different country
/// changed nothing about what got submitted. A tappable dropdown that does
/// nothing is worse than no dropdown: shown as a fixed indicator instead, so
/// there's nothing to tap that wouldn't do what it visually promises.
class ProfilePhoneField extends StatelessWidget {
  const ProfilePhoneField({
    super.key,
    required this.label,
    required this.controller,
  });

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.neutral1200),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(label, fontSize: 16, weight: FontWeight.w500),
        const Gap(8),
        Row(
          textDirection: TextDirection.ltr,
          children: [
            Expanded(child: _numberField(context, border)),
            const Gap(8),
            _dialCodeIndicator(),
          ],
        ),
      ],
    );
  }

  Widget _numberField(BuildContext context, OutlineInputBorder border) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.phone,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.neutral1200,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        suffixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: SvgPicture.asset(
            AppSvgIcons.profilePhoneFieldIcon,
            width: 18,
            height: 18,
          ),
        ),
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        enabledBorder: border,
        focusedBorder: border,
        border: border,
      ),
    );
  }

  Widget _dialCodeIndicator() {
    return Container(
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.neutral200,
        border: Border.all(color: AppColors.neutral1200),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: const CommonText(
        '+966',
        fontSize: 14,
        weight: FontWeight.w500,
        color: AppColors.neutral600,
      ),
    );
  }
}
