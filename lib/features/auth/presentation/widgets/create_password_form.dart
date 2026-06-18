import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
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
  final bool hasMinLength;
  final bool hasNumber;
  final bool hasUpperAndLower;
  final bool passwordsMatch;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthTextField(
          label: 'Password',
          controller: passwordController,
          hintText: 'Enter Your Password Here',
          obscureText: obscurePassword,
          prefixIcon: SvgPicture.asset(AppSvgIcons.eyeOffPasswordIcon),
          suffixIcon: IconButton(
            onPressed: onTogglePasswordVisibility,
            icon: Icon(
              obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: Colors.black45,
            ),
          ),
        ),
        const SizedBox(height: 12),
        AuthTextField(
          label: 'Confirm Password',
          controller: confirmPasswordController,
          hintText: 'Enter Your Confirm Password Here',
          obscureText: obscureConfirmPassword,
          prefixIcon: SvgPicture.asset(AppSvgIcons.lockIcon),
          suffixIcon: IconButton(
            onPressed: onToggleConfirmPasswordVisibility,
            icon: Icon(
              obscureConfirmPassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: Colors.black45,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            PasswordRequirementChip(
              label: 'Must Contain At Least One Number',
              isSatisfied: hasNumber,
            ),
            PasswordRequirementChip(
              label: 'At Least 8 Characters',
              isSatisfied: hasMinLength,
            ),
            PasswordRequirementChip(
              label: 'The Passwords Must Match',
              isSatisfied: passwordsMatch,
            ),
            PasswordRequirementChip(
              label: 'Must Contain Both Uppercase & Lowercase Letters',
              isSatisfied: hasUpperAndLower,
            ),
          ],
        ),
      ],
    );
  }
}
