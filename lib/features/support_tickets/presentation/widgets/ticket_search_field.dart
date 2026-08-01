import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:svg_flutter/svg.dart';

class TicketSearchField extends StatelessWidget {
  const TicketSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final clearTooltip = MaterialLocalizations.of(context).clearButtonTooltip;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: AppColors.neutral400),
    );

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return SizedBox(
          height: 50,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            style: const TextStyle(fontSize: 14, color: AppColors.neutral1200),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.white,
              hintText: context.translate.supportTicketsSearchHint,
              hintStyle: const TextStyle(
                fontSize: 14,
                // The design's neutral300 is ~1.6:1 against white — too faint
                // for a placeholder to be readable.
                color: AppColors.neutral400,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              // The design puts the glyph on the start edge (right in Arabic)
              // and swaps it for a clear affordance once there is a query.
              prefixIcon: controller.text.isNotEmpty
                  ? IconButton(
                      tooltip: clearTooltip,
                      onPressed: () {
                        controller.clear();
                        onChanged('');
                      },
                      splashRadius: 18,
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.neutral400,
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.all(12),
                      child: SvgPicture.asset(
                        AppSvgIcons.faqSearchIcon,
                        width: 18,
                        height: 18,
                      ),
                    ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 42,
                minHeight: 42,
              ),
              enabledBorder: border,
              border: border,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(
                  color: AppColors.primary500Main,
                  width: 1.2,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
