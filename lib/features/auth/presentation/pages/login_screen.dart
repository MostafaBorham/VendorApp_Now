import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/constants/app_keys.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:svg_flutter/svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_text_field.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../widgets/login_header.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController(
    text: "bbb@f.com",
  );
  final TextEditingController _passwordController = TextEditingController(
    text: "55555",
  );
  final _loginFormKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  bool get _isFormValid => _loginFormKey.currentState?.validate() ?? false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onFormChanged);
    _passwordController.addListener(_onFormChanged);
  }

  @override
  void dispose() {
    _emailController
      ..removeListener(_onFormChanged)
      ..dispose();
    _passwordController
      ..removeListener(_onFormChanged)
      ..dispose();
    super.dispose();
  }

  void _onFormChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        // padding: EdgeInsets.only(top: 30),
        height: double.maxFinite,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryGreen, AppColors.secondaryLime],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            spacing: 15,
            children: [
              Expanded(child: LoginHeader()),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 18,
                    vertical: 24,
                  ),
                  decoration: BoxDecoration(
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
                      children: [
                        AuthTextField(
                          label: context.translate.commonEmailAddressLabel,
                          controller: _emailController,
                          hintText: context.translate.commonEnterEmailHint,
                          keyboardType: TextInputType.emailAddress,
                          onValidate: (value) {
                            if (value == null || value.isEmpty) {
                              return context.translate.commonEmailRequired;
                            } else if (!RegExp(
                              r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                            ).hasMatch(value)) {
                              return context.translate.commonInvalidEmail;
                            }

                            return null;
                          },
                          prefixIcon: SvgPicture.asset(AppSvgIcons.emailIcon),
                        ),
                        const SizedBox(height: 20),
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
                          obscureText: _obscurePassword,
                          prefixIcon: SvgPicture.asset(AppSvgIcons.lockIcon),
                          suffixIcon: IconButton(
                            onPressed: _togglePasswordVisibility,
                            icon: _obscurePassword
                                ? SvgPicture.asset(
                                    AppSvgIcons.eyeOffPasswordIcon,
                                  )
                                : SvgPicture.asset(AppSvgIcons.eyePasswordIcon),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _onForgotPasswordPressed,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                        const SizedBox(height: 12),
                        Spacer(),
                        PrimaryActionButton(
                          label: context.translate.loginButton,
                          isEnabled: _isFormValid,
                          onPressed: _onLoginPressed,
                          height: 55,
                          borderRadius: 8,
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _onForgotPasswordPressed() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ForgotPasswordScreen()),
    );
  }

  void _onLoginPressed() {
    Navigator.of(context).pushNamed(
      AppRoutes.verificationScreen,
      arguments: {AppKeys.verifyLoginKey: true},
    );
  }
}
