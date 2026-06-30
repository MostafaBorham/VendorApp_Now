import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';

import '../../../../core/widgets/auth_intro_text.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../widgets/create_password_form.dart';

class CreateNewPasswordScreen extends StatefulWidget {
  const CreateNewPasswordScreen({super.key});

  @override
  State<CreateNewPasswordScreen> createState() =>
      _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState extends State<CreateNewPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController(
    text: "Basem!11",
  );
  final TextEditingController _confirmPasswordController =
      TextEditingController(text: "Basem!11");

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  String get _password => _passwordController.text.trim();
  String get _confirmPassword => _confirmPasswordController.text.trim();

  bool get _hasMinLength => _password.length >= 8;
  bool get _hasNumber => RegExp(r'\d').hasMatch(_password);
  bool get _hasUpperAndLower =>
      RegExp(r'[A-Z]').hasMatch(_password) &&
      RegExp(r'[a-z]').hasMatch(_password);
  bool get _passwordsMatch =>
      _confirmPassword.isNotEmpty && _password == _confirmPassword;
  bool get _isFormValid =>
      _password.isNotEmpty &&
      _confirmPassword.isNotEmpty &&
      _hasMinLength &&
      _hasNumber &&
      _hasUpperAndLower &&
      _passwordsMatch;
  bool get _hasPassword => _password.isNotEmpty || _confirmPassword.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onFormChanged);
    _confirmPasswordController.addListener(_onFormChanged);
  }

  @override
  void dispose() {
    _passwordController
      ..removeListener(_onFormChanged)
      ..dispose();
    _confirmPasswordController
      ..removeListener(_onFormChanged)
      ..dispose();
    super.dispose();
  }

  void _onFormChanged() {
    setState(() {});
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _toggleConfirmPasswordVisibility() {
    setState(() {
      _obscureConfirmPassword = !_obscureConfirmPassword;
    });
  }

  void _onConfirmPressed() {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.main, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    print('rebuild ==== pass');
    return AppAuthScaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
        child: Column(
          children: [
            AuthIntroText(
              title: context.translate.createPasswordTitle,
              description: context.translate.createPasswordSubtitle,
              bottomSpacing: 18,
            ),
            CreatePasswordForm(
              passwordController: _passwordController,
              confirmPasswordController: _confirmPasswordController,
              obscurePassword: _obscurePassword,
              obscureConfirmPassword: _obscureConfirmPassword,
              onTogglePasswordVisibility: _togglePasswordVisibility,
              onToggleConfirmPasswordVisibility:
                  _toggleConfirmPasswordVisibility,
              hasMinLength: _hasPassword ? _hasMinLength : null,
              hasNumber: _hasPassword ? _hasNumber : null,
              hasUpperAndLower: _hasPassword ? _hasUpperAndLower : null,
              passwordsMatch: _hasPassword ? _passwordsMatch : null,
            ),
            const Spacer(),
            PrimaryActionButton(
              label: context.translate.commonConfirm,
              isEnabled: _isFormValid,
              onPressed: _onConfirmPressed,
              height: 55,
              borderRadius: 8,
            ),
          ],
        ),
      ),
    );
  }
}
