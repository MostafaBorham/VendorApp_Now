import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/controllers/auth_async_action_controller.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/coordinators/auth_flow_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/routes/auth_route_args.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/support/vendor_auth_message_mapper.dart';

import '../../../../core/widgets/auth_intro_text.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/create_password_form.dart';

class CreateNewPasswordScreen extends ConsumerStatefulWidget {
  const CreateNewPasswordScreen({super.key, this.args, this.flowCoordinator});

  final CreateNewPasswordRouteArgs? args;
  final AuthFlowCoordinator? flowCoordinator;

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
  final AuthAsyncActionController _actionController =
      AuthAsyncActionController();
  late final AuthFlowCoordinator _flowCoordinator;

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
    _flowCoordinator =
        widget.flowCoordinator ??
        const AuthFlowCoordinator(navigator: AppNavigator());
    _passwordController.addListener(_actionController.clearError);
    _confirmPasswordController.addListener(_actionController.clearError);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = widget.args;
    _email = args?.email;
    _resetToken = args?.resetToken;
    _isPasswordResetFlow = args?.isPasswordResetFlow ?? false;
  }

  void _togglePasswordVisibility() {
    _obscurePasswordNotifier.value = !_obscurePasswordNotifier.value;
  }

  void _toggleConfirmPasswordVisibility() {
    _obscureConfirmPasswordNotifier.value =
        !_obscureConfirmPasswordNotifier.value;
  }

  Future<void> _onConfirmPressed() async {
    if (!_isFormValid || _actionController.isSubmitting) {
      return;
    }

    await _actionController.run(
      action: () => ref
          .read(changeVendorPasswordUseCaseProvider)
          .call(
            password: _password,
            email: _isPasswordResetFlow && _email != null
                ? EmailAddress.parse(_email!)
                : null,
            resetToken: _isPasswordResetFlow ? _resetToken : null,
          ),
      isMounted: () => mounted,
      mapError: _mapErrorMessage,
      onSuccess: () => _flowCoordinator.completePasswordChange(
        context,
        isPasswordResetFlow: _isPasswordResetFlow,
      ),
    );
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
                  _actionController.isSubmittingNotifier,
                  _actionController.errorMessageNotifier,
                ]),
                builder: (context, _) {
                  final isSubmitting =
                      _actionController.isSubmittingNotifier.value;
                  final obscurePassword = _obscurePasswordNotifier.value;
                  final obscureConfirmPassword =
                      _obscureConfirmPasswordNotifier.value;
                  final errorMessage =
                      _actionController.errorMessageNotifier.value;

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
      ..removeListener(_actionController.clearError)
      ..dispose();
    _confirmPasswordController
      ..removeListener(_actionController.clearError)
      ..dispose();
    _obscurePasswordNotifier.dispose();
    _obscureConfirmPasswordNotifier.dispose();
    _actionController.dispose();
    super.dispose();
  }
}
