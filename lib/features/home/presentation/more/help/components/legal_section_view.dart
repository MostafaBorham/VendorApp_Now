import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import 'legal_content.dart';

/// Renders one [LegalSection]: a bold heading followed by its paragraphs and
/// bullet points.
class LegalSectionView extends StatelessWidget {
  const LegalSectionView({super.key, required this.section});

  final LegalSection section;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          section.title,
          fontSize: 16,
          weight: FontWeight.w700,
          color: AppColors.neutral1200,
        ),
        const Gap(12),
        for (final item in section.items) ...[
          _LegalItem(item: item),
          const Gap(10),
        ],
      ],
    );
  }
}

class _LegalItem extends StatelessWidget {
  const _LegalItem({required this.item});

  final LegalParagraph item;

  @override
  Widget build(BuildContext context) {
    final text = CommonText(
      item.text,
      fontSize: 14,
      weight: FontWeight.w400,
      color: AppColors.neutral500,
    );

    if (!item.isBullet) return text;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 7),
          child: _BulletDot(),
        ),
        const Gap(10),
        Expanded(child: text),
      ],
    );
  }
}

/// Small filled dot used as a bullet marker.
class _BulletDot extends StatelessWidget {
  const _BulletDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: const BoxDecoration(
        color: AppColors.neutral500,
        shape: BoxShape.circle,
      ),
    );
  }
}
