import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// The designs' standard form field: a 16px label over a bordered box holding
/// an 18px glyph on the start edge and the text itself. Shared by the
/// suggestions form and the new-support-ticket form.
class LabeledInputField extends StatelessWidget {
  const LabeledInputField({
    super.key,
    required this.label,
    required this.hint,
    required this.unfilledIcon,
    required this.isFilled,
    required this.controller,
    required this.onChanged,
    this.filledIcon,
    this.keyboardType,
    this.multiline = false,
    this.inputFormatters,
  });

  final String label;
  final String hint;

  /// Glyph shown while the field is empty.
  final String unfilledIcon;

  /// Darker "filled" variant, where the design has one. Falls back to
  /// [unfilledIcon].
  final String? filledIcon;

  final bool isFilled;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;

  final bool multiline;

  /// Restricts what can be typed, e.g. `nameInputFormatters`.
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = isFilled
        ? AppColors.neutral1000
        : AppColors.neutral400;
    final String iconAsset = isFilled
        ? (filledIcon ?? unfilledIcon)
        : unfilledIcon;

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            label,
            fontSize: 16,
            weight: FontWeight.w500,
            color: AppColors.neutral1200,
          ),
          const Gap(8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              crossAxisAlignment: multiline
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: multiline ? 2 : 0),
                  child: SvgPicture.asset(iconAsset, width: 18, height: 18),
                ),
                const Gap(8),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onChanged: onChanged,
                    keyboardType: keyboardType,
                    inputFormatters: inputFormatters,
                    // Six lines fills the design's fixed 150px box; longer
                    // messages scroll inside it instead of growing the form.
                    minLines: multiline ? 6 : 1,
                    maxLines: multiline ? 6 : 1,
                    textInputAction: multiline
                        ? TextInputAction.newline
                        : TextInputAction.next,
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    cursorColor: AppColors.primaryGreen,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.neutral1200,
                    ),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: hint,
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        // The design's neutral300 is ~1.6:1 against white —
                        // too faint for a placeholder to be readable.
                        color: AppColors.neutral400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
