import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// A labelled text field whose prefix icon and border track the field's
/// empty/filled state:
///  - empty  → grey border + the [unfocusedIcon] (grey) variant.
///  - filled → dark border + the [focusedIcon] (dark) variant.
///
/// Purely presentational: the parent owns the value (in Riverpod) and passes
/// [isFilled] plus [onChanged], so no [StatefulWidget] is needed here.
class SuggestionField extends StatelessWidget {
  const SuggestionField({
    super.key,
    required this.label,
    required this.hint,
    required this.focusedIcon,
    required this.unfocusedIcon,
    required this.isFilled,
    required this.controller,
    required this.onChanged,
    this.keyboardType,
    this.multiline = false,
  });

  final String label;
  final String hint;

  /// Dark icon shown while the field holds text.
  final String focusedIcon;

  /// Grey icon shown while the field is empty.
  final String unfocusedIcon;

  final bool isFilled;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;

  /// When true the field grows into a multi-line comments box with the icon
  /// pinned to the top.
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = isFilled ? AppColors.black : AppColors.neutral300;
    final String iconAsset = isFilled ? focusedIcon : unfocusedIcon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          label,
          fontSize: 16,
          weight: FontWeight.w600,
          color: AppColors.black,
        ),
        const Gap(10),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: multiline ? 16 : 14,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            crossAxisAlignment: multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.only(top: multiline ? 2 : 0),
                child: SvgPicture.asset(iconAsset, width: 22, height: 22),
              ),
              const Gap(12),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  keyboardType: keyboardType,
                  minLines: multiline ? 5 : 1,
                  maxLines: multiline ? 6 : 1,
                  textInputAction: multiline
                      ? TextInputAction.newline
                      : TextInputAction.next,
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  cursorColor: AppColors.primaryGreen,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.neutral1000,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: hint,
                    hintStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: AppColors.neutral400,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
