import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:svg_flutter/svg.dart';

import '../../../../core/widgets/auth_text_field.dart';
import 'password_requirement_chip.dart';

class CreatePasswordForm extends StatelessWidget {
  const CreatePasswordForm({
    super.key,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.obscurePassword,
    required this.obscureConfirmPassword,
    required this.onTogglePasswordVisibility,
    required this.onToggleConfirmPasswordVisibility,
    required this.hasMinLength,
    required this.hasNumber,
    required this.hasUpperAndLower,
    required this.passwordsMatch,
  });

  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final VoidCallback onTogglePasswordVisibility;
  final VoidCallback onToggleConfirmPasswordVisibility;
  final bool? hasMinLength;
  final bool? hasNumber;
  final bool? hasUpperAndLower;
  final bool? passwordsMatch;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthTextField(
          label: context.translate.commonPasswordLabel,
          controller: passwordController,
          hintText: context.translate.commonEnterPasswordHint,
          obscureText: obscurePassword,
          autofillHints: const [AutofillHints.newPassword],
          autocorrect: false,
          enableSuggestions: false,
          prefixIcon: SvgPicture.asset(AppSvgIcons.lockIcon),
          suffixIcon: IconButton(
            onPressed: onTogglePasswordVisibility,
            tooltip: obscurePassword
                ? context.translate.commonShowPassword
                : context.translate.commonHidePassword,
            icon: obscurePassword
                ? SvgPicture.asset(AppSvgIcons.eyeOffPasswordIcon)
                : SvgPicture.asset(AppSvgIcons.eyePasswordIcon),
          ),
        ),
        const SizedBox(height: 12),
        AuthTextField(
          label: context.translate.passwordLabelConfirm,
          controller: confirmPasswordController,
          hintText: context.translate.passwordHintConfirm,
          obscureText: obscureConfirmPassword,
          autofillHints: const [AutofillHints.newPassword],
          autocorrect: false,
          enableSuggestions: false,
          prefixIcon: SvgPicture.asset(AppSvgIcons.lockIcon),
          suffixIcon: IconButton(
            onPressed: onToggleConfirmPasswordVisibility,
            tooltip: obscureConfirmPassword
                ? context.translate.commonShowPassword
                : context.translate.commonHidePassword,
            icon: obscureConfirmPassword
                ? SvgPicture.asset(AppSvgIcons.eyeOffPasswordIcon)
                : SvgPicture.asset(AppSvgIcons.eyePasswordIcon),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            PasswordRequirementChip(
              label: context.translate.passwordRuleNumber,
              isSatisfied: hasNumber,
            ),
            PasswordRequirementChip(
              label: context.translate.passwordRuleMinChars,
              isSatisfied: hasMinLength,
            ),
            PasswordRequirementChip(
              label: context.translate.passwordRuleMatch,
              isSatisfied: passwordsMatch,
            ),
            PasswordRequirementChip(
              label: context.translate.passwordRuleCase,
              isSatisfied: hasUpperAndLower,
            ),
          ],
        ),
      ],
    );
  }
}
