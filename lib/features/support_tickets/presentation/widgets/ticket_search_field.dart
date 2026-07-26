import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

/// Search field for narrowing the ticket list by ticket number or title.
/// Wrapped in [AnimatedBuilder] so the clear ("x") button appears/disappears
/// as the controller's text changes, even though this widget itself is
/// stateless.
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
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          style: const TextStyle(fontSize: 14, color: AppColors.neutral1000),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.white,
            hintText: context.translate.supportTicketsSearchHint,
            hintStyle: const TextStyle(
              fontSize: 14,
              color: AppColors.neutral400,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            prefixIcon: const Icon(
              Icons.search,
              size: 20,
              color: AppColors.neutral400,
            ),
            suffixIcon: controller.text.isNotEmpty
                ? GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      controller.clear();
                      onChanged('');
                    },
                    child: const Icon(
                      Icons.close,
                      size: 18,
                      color: AppColors.neutral400,
                    ),
                  )
                : null,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.neutral200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.primaryGreen,
                width: 1.2,
              ),
            ),
          ),
        );
      },
    );
  }
}
