import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/validation/email_validator.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:svg_flutter/svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_auth_scaffold.dart';
import '../../../../core/widgets/auth_text_field.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../coordinators/auth_flow_coordinator.dart';
import '../controllers/login_controller.dart';
import '../support/vendor_auth_message_mapper.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/login_header.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.loginController, this.flowCoordinator});

  final LoginController? loginController;
  final AuthFlowCoordinator? flowCoordinator;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();
  final ValueNotifier<bool> _obscurePasswordNotifier = ValueNotifier(true);
  late final LoginController _loginController;
  late final AuthFlowCoordinator _flowCoordinator;
  late final bool _ownsLoginController;

  bool get _hasRequiredFields =>
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _ownsLoginController = widget.loginController == null;
    _flowCoordinator =
        widget.flowCoordinator ??
        const AuthFlowCoordinator(navigator: AppNavigator());
    _loginController =
        widget.loginController ??
        LoginController(loginUseCase: ref.read(loginVendorUseCaseProvider));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _obscurePasswordNotifier.dispose();
    if (_ownsLoginController) {
      _loginController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppAuthScaffold(
      backgroundColor: AppColors.primaryGreen,
      useSafeArea: true,
      headerBuilder: (context, constraints) {
        final headerHeight = _headerHeightFor(constraints);
        return SizedBox(height: headerHeight, child: const LoginHeader());
      },
      bodyBuilder: (context, constraints) {
        final headerHeight = _headerHeightFor(constraints);
        final formMinHeight = (constraints.maxHeight - headerHeight - 15).clamp(
          0.0,
          double.infinity,
        );

        return SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: AnimatedBuilder(
              animation: Listenable.merge([
                _loginController,
                _emailController,
                _passwordController,
                _obscurePasswordNotifier,
              ]),
              builder: (context, _) {
                final isSubmitting = _loginController.isSubmitting;
                final obscurePassword = _obscurePasswordNotifier.value;

                return Container(
                  constraints: BoxConstraints(minHeight: formMinHeight),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 18,
                    vertical: 24,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Form(
                    key: _loginFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AuthTextField(
                              label: context.translate.commonEmailAddressLabel,
                              controller: _emailController,
                              hintText: context.translate.commonEnterEmailHint,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              onValidate: (value) {
                                if (value == null || !isValidEmail(value)) {
                                  return context.translate.commonInvalidEmail;
                                }

                                return null;
                              },
                              prefixIcon: SvgPicture.asset(
                                AppSvgIcons.emailIcon,
                              ),
                            ),
                            const SizedBox(height: 20),
                            AuthTextField(
                              label: context.translate.commonPasswordLabel,
                              onValidate: (value) {
                                if (value == null || value.isEmpty) {
                                  return context
                                      .translate
                                      .commonPasswordRequired;
                                }
                                return null;
                              },
                              controller: _passwordController,
                              hintText:
                                  context.translate.commonEnterPasswordHint,
                              obscureText: obscurePassword,
                              autofillHints: const [AutofillHints.password],
                              autocorrect: false,
                              enableSuggestions: false,
                              prefixIcon: SvgPicture.asset(
                                AppSvgIcons.lockIcon,
                              ),
                              suffixIcon: IconButton(
                                onPressed: _togglePasswordVisibility,
                                tooltip: obscurePassword
                                    ? context.translate.commonShowPassword
                                    : context.translate.commonHidePassword,
                                icon: obscurePassword
                                    ? SvgPicture.asset(
                                        AppSvgIcons.eyeOffPasswordIcon,
                                      )
                                    : SvgPicture.asset(
                                        AppSvgIcons.eyePasswordIcon,
                                      ),
                              ),
                            ),
                            if (_loginController.error != null) ...[
                              const SizedBox(height: 14),
                              AuthErrorBanner(
                                message: _buildLoginErrorMessage(),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: isSubmitting
                                    ? null
                                    : _onForgotPasswordPressed,
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  context.translate.loginForgotPassword,
                                  style: const TextStyle(
                                    color: AppColors.primary500Main,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.primary500Main,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: PrimaryActionButton(
                            label: context.translate.loginButton,
                            isEnabled: _hasRequiredFields && !isSubmitting,
                            isLoading: isSubmitting,
                            onPressed: _onLoginPressed,
                            height: 55,
                            borderRadius: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  double _headerHeightFor(BoxConstraints constraints) {
    return constraints.maxHeight >= 720 ? 220.0 : 180.0;
  }

  void _togglePasswordVisibility() {
    _obscurePasswordNotifier.value = !_obscurePasswordNotifier.value;
  }

  void _onForgotPasswordPressed() {
    _flowCoordinator.openForgotPassword(context);
  }

  Future<void> _onLoginPressed() async {
    FocusScope.of(context).unfocus();
    _loginController.clearError();

    if (!(_loginFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final result = await _loginController.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted || result == null) {
      return;
    }

    await _flowCoordinator.completeLogin(context, result);
  }

  String _buildLoginErrorMessage() {
    final error = _loginController.error;
    if (error == null) {
      return '';
    }
    return VendorAuthMessageMapper.login(context.translate, error);
  }
}
