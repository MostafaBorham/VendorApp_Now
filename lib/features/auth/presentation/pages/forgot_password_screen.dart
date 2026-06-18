import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_intro_text.dart';
import '../../../../core/widgets/auth_top_banner.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/widgets/screen_home_indicator.dart';
import 'verification_screen.dart';
import '../widgets/forgot_password_email_section.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();

  bool get _isFormValid => _emailController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onFormChanged);
  }

  @override
  void dispose() {
    _emailController
      ..removeListener(_onFormChanged)
      ..dispose();
    super.dispose();
  }

  void _onFormChanged() {
    setState(() {});
  }

  void _onRequestOtpPressed() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const VerificationScreen()));
  }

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
                padding: const EdgeInsets.fromLTRB(18, 40, 18, 14),
                child: Column(
                  children: [
                    const AuthIntroText(
                      title: 'Forgot Password',
                      description:
                          'The Activation Verification Will Be Sent To Your\nEmail',
                      width: 265,
                      bottomSpacing: 18,
                    ),
                    ForgotPasswordEmailSection(controller: _emailController),
                    const Spacer(),
                    PrimaryActionButton(
                      label: 'Request OTP',
                      isEnabled: _isFormValid,
                      onPressed: _onRequestOtpPressed,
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
