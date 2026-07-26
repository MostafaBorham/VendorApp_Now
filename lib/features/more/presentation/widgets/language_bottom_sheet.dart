import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/constants/enums.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/functions.dart';
import 'package:nowdelivery_vendor_app/core/l10n/local.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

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
    // Watched (not read-once) so the checkmark stays correct if the locale
    // ever changes while this sheet is open — there was previously a
    // second, non-reactive "which one is checked" state living only in this
    // sheet, which could disagree with the real app locale if the async
    // change below ever failed after that shadow state had already flipped.
    final selected = ref.watch(appLocalizationProvider).value?.lang;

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
          _LanguageOption(
            label: context.translate.settingsLanguageEnglish,
            isSelected: selected == AppLanguages.en,
            onTap: () => _selectLanguage(context, ref, AppLanguages.en),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
          _LanguageOption(
            label: context.translate.settingsLanguageArabic,
            isSelected: selected == AppLanguages.ar,
            onTap: () => _selectLanguage(context, ref, AppLanguages.ar),
          ),

          const Gap(8),
        ],
      ),
    );
  }

  Future<void> _selectLanguage(
    BuildContext context,
    WidgetRef ref,
    AppLanguages language,
  ) async {
    // Awaited (not fire-and-forget) before popping — previously the sheet
    // closed immediately regardless of whether the switch had actually
    // applied yet, which could look inconsistent if anything ever read the
    // locale in between.
    await changAppLanguage(
      ref.read(appLocalizationProvider.notifier),
      language,
    );

    if (!context.mounted) return;
    Navigator.of(context).pop();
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
    return Semantics(
      selected: isSelected,
      button: true,
      // The checkmark alone is a purely visual indicator of selection — a
      // screen-reader user has no other way to tell which language is
      // currently active.
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Row(
            children: [
              if (isSelected) SvgPicture.asset(AppSvgIcons.checkmarkIcon),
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
