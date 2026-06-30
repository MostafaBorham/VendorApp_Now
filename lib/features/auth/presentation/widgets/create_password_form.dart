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
/*          onValidate: (value) {
            if (value == null || value.isEmpty) {
              return 'Password is required';
            } else if (value.length < 6) {
              return 'Password must be at least 6 length';
            }

            return null;
          },*/
          controller: passwordController,
          hintText: context.translate.commonEnterPasswordHint,
          obscureText: obscurePassword,
          prefixIcon: SvgPicture.asset(
            AppSvgIcons.lockIcon,
          ),
          suffixIcon: IconButton(
            onPressed: onTogglePasswordVisibility,
            icon: obscurePassword
                ? SvgPicture.asset(
              AppSvgIcons.eyeOffPasswordIcon,
            )
                : SvgPicture.asset(
              AppSvgIcons.eyePasswordIcon,
            ),
          ),
        ),
        const SizedBox(height: 12),
        AuthTextField(
          label: context.translate.passwordLabelConfirm,
/*          onValidate: (value) {
            if (value == null || value.isEmpty) {
              return 'Password is required';
            } else if (value.length < 6) {
              return 'Password must be at least 6 length';
            }
            else if (value.toString()!= passwordController.text) {
              return 'confirm Password is not match password';
            }

            return null;
          },*/
          controller: confirmPasswordController,
          hintText: context.translate.passwordHintConfirm,
          obscureText: obscureConfirmPassword,
          prefixIcon: SvgPicture.asset(
            AppSvgIcons.lockIcon,
          ),
          suffixIcon: IconButton(
            onPressed: onToggleConfirmPasswordVisibility,
            icon: obscureConfirmPassword
                ? SvgPicture.asset(
              AppSvgIcons.eyeOffPasswordIcon,
            )
                : SvgPicture.asset(
              AppSvgIcons.eyePasswordIcon,
            ),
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
