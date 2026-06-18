import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_intro_text.dart';
import '../../../../core/widgets/auth_top_banner.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/widgets/screen_home_indicator.dart';
import '../widgets/create_password_form.dart';

class CreateNewPasswordScreen extends StatefulWidget {
  const CreateNewPasswordScreen({super.key});

  @override
  State<CreateNewPasswordScreen> createState() =>
      _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState extends State<CreateNewPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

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

  void _onConfirmPressed() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            AuthTopBanner(
              onBackPressed: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 38, 18, 14),
                child: Column(
                  children: [
                    const AuthIntroText(
                      title: 'Create A New Password',
                      description:
                          'Please Add A Strong Password To Protect Your\nData',
                      width: 270,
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
                      hasMinLength: _hasMinLength,
                      hasNumber: _hasNumber,
                      hasUpperAndLower: _hasUpperAndLower,
                      passwordsMatch: _passwordsMatch,
                    ),
                    const Spacer(),
                    PrimaryActionButton(
                      label: 'Confirm',
                      isEnabled: _isFormValid,
                      onPressed: _onConfirmPressed,
                      height: 40,
                      borderRadius: 8,
                    ),
                    const SizedBox(height: 24),
                    const ScreenHomeIndicator(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
