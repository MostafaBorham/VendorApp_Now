import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/constants/app_keys.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:svg_flutter/svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_text_field.dart';
import '../../../../core/widgets/primary_action_button.dart';
import 'forgot_password_screen.dart';
import 'verification_screen.dart';
import '../widgets/login_form_card.dart';
import '../widgets/login_header.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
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
      resizeToAvoidBottomInset: true,
      body: Container(
        padding: EdgeInsets.only(top: 30),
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
              LoginHeader(),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Form(
                    key: _loginFormKey,
                    child: LoginFormCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              AuthTextField(
                                label: 'Email Address',
                                controller: _emailController,
                                hintText: 'Enter Your Email Address Here',
                                keyboardType: TextInputType.emailAddress,
                                onValidate: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Email is required';
                                  } else if (!RegExp(
                                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                  ).hasMatch(value)) {
                                    return 'Please enter a valid email';
                                  }

                                  return null;
                                },
                                prefixIcon: SvgPicture.asset(
                                  AppSvgIcons.emailIcon,
                                ),
                              ),
                              const SizedBox(height: 20),
                              AuthTextField(
                                label: 'Password',
                                onValidate: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Password is required';
                                  } else if (value.length < 6) {
                                    return 'Password must be at least 6 length';
                                  }

                                  return null;
                                },
                                controller: _passwordController,
                                hintText: 'Enter Your Password Here',
                                obscureText: _obscurePassword,
                                prefixIcon: SvgPicture.asset(
                                  AppSvgIcons.lockIcon,
                                ),
                                suffixIcon: IconButton(
                                  onPressed: _togglePasswordVisibility,
                                  icon: _obscurePassword
                                      ? SvgPicture.asset(
                                          AppSvgIcons.eyeOffPasswordIcon,
                                        )
                                      : SvgPicture.asset(
                                          AppSvgIcons.eyePasswordIcon,
                                        ),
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
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    'Forgot Password?',
                                    style: TextStyle(
                                      color: AppColors.success,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      decoration: TextDecoration.underline,
                                      decorationColor: AppColors.success,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          PrimaryActionButton(
                            label: 'Log in',
                            isEnabled: _isFormValid,
                            onPressed: _onLoginPressed,
                            height: 55,
                            borderRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    /*return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            const LoginHeader(),
            LoginFormCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AuthTextField(
                    label: 'Email Address',
                    controller: _emailController,
                    hintText: 'Enter Your Email Address Here',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 20),
                  AuthTextField(
                    label: 'Password',
                    controller: _passwordController,
                    hintText: 'Enter Your Password Here',
                    obscureText: _obscurePassword,
                    prefixIcon: Icons.lock_outline,
                    suffixIcon: IconButton(
                      onPressed: _togglePasswordVisibility,
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.black45,
                      ),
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
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.success,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 220),
                  PrimaryActionButton(
                    label: 'Log in',
                    isEnabled: _isFormValid,
                    onPressed: _onLoginPressed,
                    borderRadius: 8,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );*/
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
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.verificationScreen,arguments: {
      AppKeys.verifyLoginKey : true
    });
  }
}
