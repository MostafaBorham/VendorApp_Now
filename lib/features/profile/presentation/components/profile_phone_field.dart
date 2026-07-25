import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// The editable phone-number field on the edit-profile form: a number
/// [TextFormField] beside a [CountryCodePicker] box (flag + dropdown). Laid out
/// left-to-right since the number and country selector are inherently LTR.
class ProfilePhoneField extends StatelessWidget {
  const ProfilePhoneField({
    super.key,
    required this.label,
    required this.controller,
    this.initialCountryCode = 'SA',
    this.onCountryChanged,
  });

  final String label;
  final TextEditingController controller;
  final String initialCountryCode;
  final ValueChanged<CountryCode>? onCountryChanged;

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
            _countryBox(),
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

  Widget _countryBox() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.neutral1200),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: CountryCodePicker(
        onChanged: onCountryChanged ?? (_) {},
        initialSelection: initialCountryCode,
        favorite: const ['+966', 'SA'],
        showFlagMain: true,
        hideMainText: true,
        showDropDownButton: true,
        flagWidth: 20,
        padding: EdgeInsets.zero,
      ),
    );
  }
}
