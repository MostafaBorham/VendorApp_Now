import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// A labelled field on the edit-profile form: label on top, then a rounded box
/// with the leading [iconAsset] and the field content.
///
/// Editable when a [controller] is given (renders a [TextFormField]);
/// otherwise read-only, showing [value]. Read-only + `enabled: false` gives the
/// grey disabled fill (email/country/city in the design).
class ProfileField extends StatelessWidget {
  const ProfileField({
    super.key,
    required this.label,
    required this.iconAsset,
    this.value,
    this.controller,
    this.keyboardType,
    this.inputFormatters,
    this.enabled = true,
  }) : assert(
         controller != null || value != null,
         'Provide a controller (editable) or a value (read-only).',
       );

  final String label;
  final String iconAsset;
  final String? value;
  final TextEditingController? controller;
  final TextInputType? keyboardType;

  /// Restricts what can be typed, e.g. `nameInputFormatters`.
  final List<TextInputFormatter>? inputFormatters;

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(label, fontSize: 16, weight: FontWeight.w500),
        const Gap(8),
        controller != null ? _editable(context) : _readOnly(),
      ],
    );
  }

  Widget _editable(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.neutral1200),
    );
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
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
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12),
          child: SvgPicture.asset(iconAsset, width: 18, height: 18),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        enabledBorder: border,
        focusedBorder: border,
        border: border,
      ),
    );
  }

  Widget _readOnly() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: enabled ? AppColors.white : AppColors.neutral200,
        border: Border.all(color: AppColors.neutral1200),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          SvgPicture.asset(iconAsset, width: 18, height: 18),
          const Gap(8),
          Expanded(
            child: CommonText(
              value!,
              fontSize: 14,
              weight: FontWeight.w400,
              alignment: TextAlign.start,
              maxlines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
