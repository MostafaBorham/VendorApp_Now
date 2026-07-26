import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../../domain/constants/complaint_submission_type.dart';

class SubmissionTypeToggle extends StatelessWidget {
  const SubmissionTypeToggle({
    super.key,
    required this.type,
    required this.onChanged,
  });

  final ComplaintSubmissionType type;
  final ValueChanged<ComplaintSubmissionType> onChanged;

  bool get _isComplaint => type == ComplaintSubmissionType.complaint;

  void _toggle() => onChanged(
    _isComplaint
        ? ComplaintSubmissionType.suggestion
        : ComplaintSubmissionType.complaint,
  );

  @override
  Widget build(BuildContext context) {
    final suggestionLabel = ComplaintSubmissionType.suggestion.label(context);
    final complaintLabel = ComplaintSubmissionType.complaint.label(context);
    final isComplaint = _isComplaint;

    return Semantics(
      toggled: isComplaint,
      button: true,
      label: isComplaint ? complaintLabel : suggestionLabel,
      onTap: _toggle,
      excludeSemantics: true,
      child: Row(
        children: [
          CommonText(
            suggestionLabel,
            fontSize: 14,
            weight: FontWeight.w500,
            color: isComplaint
                ? AppColors.neutral400
                : AppColors.primary500Main,
          ),
          const Gap(10),
          _TypePillSwitch(
            isComplaint: isComplaint,
            onChanged: (_) => _toggle(),
          ),
          const Gap(10),
          CommonText(
            complaintLabel,
            fontSize: 14,
            weight: FontWeight.w500,
            color: isComplaint ? AppColors.notAvailColor : AppColors.neutral400,
          ),
        ],
      ),
    );
  }
}

class _TypePillSwitch extends StatelessWidget {
  const _TypePillSwitch({required this.isComplaint, required this.onChanged});

  final bool isComplaint;
  final ValueChanged<bool> onChanged;

  static const Duration _duration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final tooltip = context.translate.suggestionTypeToggleTooltip;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkResponse(
          onTap: () => onChanged(!isComplaint),
          radius: 24,
          child: AnimatedContainer(
            duration: _duration,
            curve: Curves.easeInOut,
            width: 44,
            height: 24,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isComplaint
                  ? AppColors.errorLight
                  : AppColors.surfaceGreenLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: AnimatedAlign(
              duration: _duration,
              curve: Curves.easeInOut,
              alignment: isComplaint
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: isComplaint
                      ? AppColors.notAvailColor
                      : AppColors.primary500Main,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
