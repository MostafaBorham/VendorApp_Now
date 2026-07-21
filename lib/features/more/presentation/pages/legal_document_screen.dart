import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/help/legal_content.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/help/legal_section_view.dart';

/// Owns the scroll controller so the always-visible green scrollbar works
/// without a [StatefulWidget]; disposed automatically with the screen.
final _legalScrollControllerProvider = Provider.autoDispose<ScrollController>((
  ref,
) {
  final controller = ScrollController();
  ref.onDispose(controller.dispose);
  return controller;
});

/// One screen reused for both Privacy Policy and Terms & Conditions — only the
/// [title] and [sections] differ.
class LegalDocumentScreen extends ConsumerWidget {
  const LegalDocumentScreen({
    super.key,
    required this.title,
    required this.sections,
  });

  final String title;
  final List<LegalSection> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(_legalScrollControllerProvider);

    return Scaffold(
      appBar: CommonAppBarWithBackButton(title: title),
      backgroundColor: AppColors.white,
      body: RawScrollbar(
        controller: controller,
        thumbVisibility: true,
        thumbColor: AppColors.primary500Main,
        thickness: 5,
        radius: const Radius.circular(10),
        child: SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < sections.length; i++) ...[
                LegalSectionView(section: sections[i]),
                if (i != sections.length - 1) const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
