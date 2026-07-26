import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/constants/app_keys.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/support/vendor_auth_message_mapper.dart';

import '../../../../core/widgets/auth_intro_text.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/create_password_form.dart';

class CreateNewPasswordScreen extends ConsumerStatefulWidget {
  const CreateNewPasswordScreen({super.key});

  @override
  ConsumerState<CreateNewPasswordScreen> createState() =>
      _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState
    extends ConsumerState<CreateNewPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final ValueNotifier<bool> _obscurePasswordNotifier = ValueNotifier(true);
  final ValueNotifier<bool> _obscureConfirmPasswordNotifier = ValueNotifier(
    true,
  );
  final ValueNotifier<bool> _isSubmittingNotifier = ValueNotifier(false);
  final ValueNotifier<String?> _errorMessageNotifier = ValueNotifier(null);

  String? _email;
  String? _resetToken;
  bool _isPasswordResetFlow = false;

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
    _passwordController.addListener(_clearErrorMessage);
    _confirmPasswordController.addListener(_clearErrorMessage);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        const <String, dynamic>{};
    _email = args[AppKeys.authEmailKey] as String?;
    _resetToken = args[AppKeys.authResetTokenKey] as String?;
    _isPasswordResetFlow = args[AppKeys.passwordResetFlowKey] as bool? ?? false;
  }

  void _clearErrorMessage() {
    if (_errorMessageNotifier.value != null) {
      _errorMessageNotifier.value = null;
    }
  }

  void _togglePasswordVisibility() {
    _obscurePasswordNotifier.value = !_obscurePasswordNotifier.value;
  }

  void _toggleConfirmPasswordVisibility() {
    _obscureConfirmPasswordNotifier.value =
        !_obscureConfirmPasswordNotifier.value;
  }

  Future<void> _onConfirmPressed() async {
    if (!_isFormValid || _isSubmittingNotifier.value) {
      return;
    }

    _isSubmittingNotifier.value = true;
    _errorMessageNotifier.value = null;

    try {
      final result = await ref
          .read(changeVendorPasswordUseCaseProvider)
          .call(
            password: _password,
            email: _isPasswordResetFlow && _email != null
                ? EmailAddress.parse(_email!)
                : null,
            resetToken: _isPasswordResetFlow ? _resetToken : null,
          );

      if (!result.isSuccess) {
        if (!mounted) {
          return;
        }
        _errorMessageNotifier.value = _mapErrorMessage(
          result.failureOrNull ?? const UnknownFailure(),
        );
        return;
      }

      if (!mounted) {
        return;
      }

      final targetRoute = _isPasswordResetFlow
          ? AppRoutes.loginScreen
          : AppRoutes.main;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(targetRoute, (route) => false);
    } catch (error) {
      if (!mounted) {
        return;
      }

      _errorMessageNotifier.value = _mapErrorMessage(mapToAppFailure(error));
    } finally {
      if (mounted) {
        _isSubmittingNotifier.value = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppAuthScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _passwordController,
                  _confirmPasswordController,
                  _obscurePasswordNotifier,
                  _obscureConfirmPasswordNotifier,
                  _isSubmittingNotifier,
                  _errorMessageNotifier,
                ]),
                builder: (context, _) {
                  final isSubmitting = _isSubmittingNotifier.value;
                  final obscurePassword = _obscurePasswordNotifier.value;
                  final obscureConfirmPassword =
                      _obscureConfirmPasswordNotifier.value;
                  final errorMessage = _errorMessageNotifier.value;

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 48,
                      horizontal: 16,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            AuthIntroText(
                              title: context.translate.createPasswordTitle,
                              description:
                                  context.translate.createPasswordSubtitle,
                              bottomSpacing: 18,
                            ),
                            CreatePasswordForm(
                              passwordController: _passwordController,
                              confirmPasswordController:
                                  _confirmPasswordController,
                              obscurePassword: obscurePassword,
                              obscureConfirmPassword: obscureConfirmPassword,
                              onTogglePasswordVisibility:
                                  _togglePasswordVisibility,
                              onToggleConfirmPasswordVisibility:
                                  _toggleConfirmPasswordVisibility,
                              hasMinLength: _hasPassword ? _hasMinLength : null,
                              hasNumber: _hasPassword ? _hasNumber : null,
                              hasUpperAndLower: _hasPassword
                                  ? _hasUpperAndLower
                                  : null,
                              passwordsMatch: _hasPassword
                                  ? _passwordsMatch
                                  : null,
                            ),
                            if (errorMessage != null) ...[
                              const SizedBox(height: 16),
                              AuthErrorBanner(message: errorMessage),
                            ],
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: PrimaryActionButton(
                            label: context.translate.commonConfirm,
                            isEnabled: _isFormValid && !isSubmitting,
                            isLoading: isSubmitting,
                            onPressed: _onConfirmPressed,
                            height: 55,
                            borderRadius: 8,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  String _mapErrorMessage(Object error) {
    return VendorAuthMessageMapper.createPassword(context.translate, error);
  }

  @override
  void dispose() {
    _passwordController
      ..removeListener(_clearErrorMessage)
      ..dispose();
    _confirmPasswordController
      ..removeListener(_clearErrorMessage)
      ..dispose();
    _obscurePasswordNotifier.dispose();
    _obscureConfirmPasswordNotifier.dispose();
    _isSubmittingNotifier.dispose();
    _errorMessageNotifier.dispose();
    super.dispose();
  }
}
