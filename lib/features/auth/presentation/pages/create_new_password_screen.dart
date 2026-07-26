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

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  String? _email;
  String? _resetToken;
  bool _isPasswordResetFlow = false;
  String? _errorMessage;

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Read synchronously here (as VerificationScreen already does) rather
    // than via a postFrameCallback: ModalRoute is already available by this
    // point, and a postFrameCallback that fires after this widget is
    // unmounted (e.g. a race with a forced-logout redirect) would call
    // ModalRoute.of(context) on a disposed State's context.
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        const <String, dynamic>{};
    _email = args[AppKeys.authEmailKey] as String?;
    _resetToken = args[AppKeys.authResetTokenKey] as String?;
    _isPasswordResetFlow = args[AppKeys.passwordResetFlowKey] as bool? ?? false;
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
        setState(() {
          _errorMessage = _mapErrorMessage(
            result.failureOrNull ?? const UnknownFailure(),
          );
        });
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

      setState(() {
        _errorMessage = _mapErrorMessage(mapToAppFailure(error));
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
              hasUpperAndLower: _hasPassword ? _hasUpperAndLower : null,
              passwordsMatch: _hasPassword ? _passwordsMatch : null,
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              AuthErrorBanner(message: _errorMessage),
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

  String _mapErrorMessage(Object error) {
    return VendorAuthMessageMapper.createPassword(context.translate, error);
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
}
