import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import 'language_provider.dart';

/// Opens the language-selection bottom sheet from the More screen.
Future<void> showLanguageBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const LanguageBottomSheet(),
  );
}

/// Bottom sheet listing the available app languages.
///
/// The active language carries a check; tapping a row updates
/// [languageProvider] and closes the sheet. All state lives in Riverpod, so
/// this is a [ConsumerWidget] — no [StatefulWidget] is involved.
class LanguageBottomSheet extends ConsumerWidget {
  const LanguageBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(languageProvider);
    const languages = AppLanguage.values;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Gap(12),
          const Center(child: _DragHandle()),
          const Gap(18),
          CommonText(
            context.translate.languageTitle,
            fontSize: 16,
            weight: FontWeight.w600,
            color: AppColors.neutral1300,
            alignment: TextAlign.center,
          ),
          const Gap(16),
          const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
          for (var i = 0; i < languages.length; i++) ...[
            _LanguageOption(
              label: languages[i].label,
              isSelected: languages[i] == selected,
              onTap: () {
                ref.read(languageProvider.notifier).select(languages[i]);
                Navigator.of(context).pop();
              },
            ),
            if (i != languages.length - 1)
              const Divider(
                height: 1,
                thickness: 1,
                color: AppColors.neutral200,
              ),
          ],
          const Gap(8),
        ],
      ),
    );
  }
}

/// A single selectable language row: an optional leading check on the left and
/// the language label aligned to the right.
class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        child: Row(
          children: [
            if (isSelected) SvgPicture.asset("assets/icons/choosed.svg"),
            const Spacer(),
            CommonText(
              label,
              fontSize: 16,
              weight: FontWeight.w500,
              color: AppColors.neutral1200,
            ),
          ],
        ),
      ),
    );
  }
}

/// Light grey grab handle shown at the top of the sheet.
class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      height: 5,
      decoration: BoxDecoration(
        color: AppColors.neutral200,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
