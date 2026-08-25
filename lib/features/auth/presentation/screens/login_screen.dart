import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/validation/email_validator.dart';
import 'package:nowdelivery_vendor_app/features/auth/di/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/notifications/di/notifications_providers.dart';
import 'package:svg_flutter/svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_auth_scaffold.dart';
import '../../../../core/widgets/auth_text_field.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../controllers/login_controller.dart';
import '../coordinators/auth_flow_coordinator.dart';
import '../coordinators/auth_flow_providers.dart';
import '../mappers/vendor_auth_message_mapper.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/login_header.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.loginController});

  final LoginController? loginController;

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
    _flowCoordinator = ref.read(authFlowCoordinatorProvider);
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
      backgroundGradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.primaryGreen, AppColors.secondaryLime],
      ),
      useSafeArea: true,
      headerBuilder: (context, constraints) => const LoginHeader(),
      bodyBuilder: (context, _) => AnimatedBuilder(
        animation: Listenable.merge([
          _loginController,
          _emailController,
          _passwordController,
          _obscurePasswordNotifier,
        ]),
        builder: (context, _) {
          final isSubmitting = _loginController.isSubmitting;
          final obscurePassword = _obscurePasswordNotifier.value;
          // Scaffold's resizeToAvoidBottomInset already lifts this card above
          // the keyboard, so the pinned button (below) lands right on top of
          // it. When the keyboard is open the home-indicator strip is behind
          // it — drop that safe-area gap so the button sits flush.
          final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

          return Container(
            // The design leaves 12px under the button, then the system
            // home-indicator strip — the card itself runs to the edge.
            padding: EdgeInsets.only(
              left: 18,
              right: 18,
              top: 24,
              bottom:
                  12 +
                  (keyboardOpen ? 0 : MediaQuery.viewPaddingOf(context).bottom),
            ),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Form(
              key: _loginFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fields scroll when the keyboard squeezes them; the button
                  // stays pinned to the bottom, just above the keyboard.
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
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
                            prefixIcon: SvgPicture.asset(AppSvgIcons.emailIcon),
                          ),
                          const SizedBox(height: 16),
                          AuthTextField(
                            label: context.translate.commonPasswordLabel,
                            onValidate: (value) {
                              if (value == null || value.isEmpty) {
                                return context.translate.commonPasswordRequired;
                              }
                              return null;
                            },
                            controller: _passwordController,
                            hintText: context.translate.commonEnterPasswordHint,
                            obscureText: obscurePassword,
                            autofillHints: const [AutofillHints.password],
                            autocorrect: false,
                            enableSuggestions: false,
                            prefixIcon: SvgPicture.asset(AppSvgIcons.lockIcon),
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
                            AuthErrorBanner(message: _buildLoginErrorMessage()),
                          ],
                          const SizedBox(height: 12),
                          Align(
                            // Design places the link on the far side of the
                            // card, i.e. the left edge in RTL.
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              onPressed: isSubmitting
                                  ? null
                                  : _onForgotPasswordPressed,
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                context.translate.loginForgotPassword,
                                style: const TextStyle(
                                  color: AppColors.primary600,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  height: 1.5,
                                  decoration: TextDecoration.underline,
                                  decorationColor: AppColors.primary600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: PrimaryActionButton(
                      label: context.translate.loginButton,
                      isEnabled: _hasRequiredFields && !isSubmitting,
                      isLoading: isSubmitting,
                      onPressed: _onLoginPressed,
                      height: 55,
                      borderRadius: 10,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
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

    unawaited(_bootstrapNotificationsAfterLogin(ref));

    await _flowCoordinator.completeLogin(context, result);
  }

  Future<void> _bootstrapNotificationsAfterLogin(WidgetRef ref) async {
    final fcm = ref.read(firebaseNotificationServiceProvider);
    final registrar = ref.read(notificationDeviceTokenRegistrarProvider);
    final sessionStore = ref.read(sessionStoreProvider);
    try {
      if (!fcm.isConfigured) {
        try {
          await fcm.initialize(
            onTokenRefresh: (newToken) async {
              try {
                await sessionStore.storeFcmDeviceToken(newToken);
                await registrar.registerTokenIfNeeded(newToken);
              } catch (error, stack) {
                CrashReporter.recordError(
                  error,
                  stack,
                  reason: 'LoginScreen.onTokenRefreshCb',
                );
              }
            },
          );
        } catch (error, stack) {
          CrashReporter.recordError(
            error,
            stack,
            reason: 'LoginScreen.fcmInitialize',
          );
        }
      }
      final String? token;
      try {
        token = await fcm.getToken();
      } catch (error, stack) {
        CrashReporter.recordError(
          error,
          stack,
          reason: 'LoginScreen.fcmGetToken',
        );
        return;
      }
      if (token != null && token.isNotEmpty) {
        try {
          await sessionStore.storeFcmDeviceToken(token);
        } catch (_) {}
      }
      await registrar.registerTokenIfNeeded(token);
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'LoginScreen.bootstrapNotificationsAfterLogin',
      );
    }
  }

  String _buildLoginErrorMessage() {
    final error = _loginController.error;
    if (error == null) {
      return '';
    }
    return VendorAuthMessageMapper.login(context.translate, error);
  }
}
