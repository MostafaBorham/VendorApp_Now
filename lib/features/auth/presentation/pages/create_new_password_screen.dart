import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/constants/app_keys.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/support/vendor_auth_message_mapper.dart';

import '../../../../core/theme/app_colors.dart';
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
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final VendorAuthRepository _authRepository = VendorAuthRepository();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  String? _email;
  String? _resetCode;
  bool _isPasswordResetFlow = false;
  String? _errorMessage;

  String get _password => _passwordController.text.trim();
  String get _confirmPassword => _confirmPasswordController.text.trim();

  bool get _hasMinLength => _password.length >= 8;
  bool get _hasNumber => RegExp(r'\d').hasMatch(_password);
  bool get _hasLetter => RegExp(r'[A-Za-z]').hasMatch(_password);
  bool get _passwordsMatch =>
      _confirmPassword.isNotEmpty && _password == _confirmPassword;
  bool get _isFormValid =>
      _password.isNotEmpty &&
      _confirmPassword.isNotEmpty &&
      _hasMinLength &&
      _hasNumber &&
      _hasLetter &&
      _passwordsMatch;
  bool get _hasPassword => _password.isNotEmpty || _confirmPassword.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onFormChanged);
    _confirmPasswordController.addListener(_onFormChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
          const <String, dynamic>{};
      _email = args[AppKeys.authEmailKey] as String?;
      _resetCode = args[AppKeys.authResetCodeKey] as String?;
      _isPasswordResetFlow =
          args[AppKeys.passwordResetFlowKey] as bool? ?? false;
    });
  }

  void _onFormChanged() {
    setState(() {
      _errorMessage = null;
    });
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

  Future<void> _onConfirmPressed() async {
    if (!_isFormValid || _isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await _authRepository.changePassword(
        password: _password,
        email: _isPasswordResetFlow ? _email : null,
        code: _isPasswordResetFlow ? _resetCode : null,
      );

      if (!mounted) {
        return;
      }

      final targetRoute = _isPasswordResetFlow
          ? AppRoutes.loginScreen
          : AppRoutes.main;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(targetRoute, (route) => false);
    } on VendorAuthException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = _mapErrorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
              hasUpperAndLower: _hasPassword ? _hasLetter : null,
              passwordsMatch: _hasPassword ? _passwordsMatch : null,
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.errorLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.danger),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: AppColors.danger,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const Spacer(),
            PrimaryActionButton(
              label: context.translate.commonConfirm,
              isEnabled: _isFormValid && !_isSubmitting,
              isLoading: _isSubmitting,
              onPressed: _onConfirmPressed,
              height: 55,
              borderRadius: 8,
            ),
          ],
        ),
      ),
    );
  }

  String _mapErrorMessage(VendorAuthException error) {
    return VendorAuthMessageMapper.createPassword(context.translate, error);
  }

  @override
  void dispose() {
    _authRepository.dispose();
    _passwordController
      ..removeListener(_onFormChanged)
      ..dispose();
    _confirmPasswordController
      ..removeListener(_onFormChanged)
      ..dispose();
    super.dispose();
  }
}
