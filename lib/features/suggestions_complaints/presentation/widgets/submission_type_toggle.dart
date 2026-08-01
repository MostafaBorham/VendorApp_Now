import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import '../../domain/constants/complaint_submission_type.dart';
import '../utils/submission_labels.dart';

/// The two submission-type options, side by side. Suggestion comes first so it
/// sits on the reading-direction start edge, like the design.
class SubmissionTypeToggle extends StatelessWidget {
  const SubmissionTypeToggle({
    super.key,
    required this.type,
    required this.onChanged,
  });

  final ComplaintSubmissionType type;
  final ValueChanged<ComplaintSubmissionType> onChanged;

  static const List<ComplaintSubmissionType> _options = [
    ComplaintSubmissionType.suggestion,
    ComplaintSubmissionType.complaint,
  ];

  static String _iconAsset(ComplaintSubmissionType option) => switch (option) {
    ComplaintSubmissionType.suggestion =>
      AppSvgIcons.submissionTypeSuggestionIcon,
    ComplaintSubmissionType.complaint =>
      AppSvgIcons.submissionTypeComplaintIcon,
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (index, option) in _options.indexed) ...[
          if (index > 0) const Gap(12),
          Expanded(
            child: _TypeOption(
              label: option.label(context),
              iconAsset: _iconAsset(option),
              isSelected: type == option,
              onTap: () => onChanged(option),
            ),
          ),
        ],
      ],
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.label,
    required this.iconAsset,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isSelected ? AppColors.neutral1200 : AppColors.neutral400,
            ),
          ),
          child: Row(
            children: [
              SvgPicture.asset(iconAsset, width: 18, height: 18),
              const Gap(8),
              Expanded(
                child: CommonText(
                  label,
                  fontSize: 14,
                  weight: FontWeight.w400,
                  color: AppColors.neutral1200,
                  maxlines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Gap(8),
              _RadioDot(isSelected: isSelected),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.primary500Main : AppColors.neutral300,
        ),
      ),
      child: isSelected
          ? Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.primary500Main,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}
