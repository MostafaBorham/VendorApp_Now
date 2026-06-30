import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/constants/app_keys.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/widgets/screen_home_indicator.dart';
import '../widgets/forgot_password_email_section.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();

  bool get _isFormValid => _emailFormKey.currentState?.validate() ?? false;
  final _emailFormKey = GlobalKey<FormState>();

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
    Navigator.of(context).pushNamed(
      AppRoutes.verificationScreen,
      arguments: {AppKeys.verifyLoginKey: false},
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppAuthScaffold(
      body: Padding(
        padding: EdgeInsetsGeometry.only(top: 48, right: 20, left: 20),
        child: Column(
          spacing: 20,
          children: [
            Column(
              children: [
                Text(
                  context.translate.forgotPasswordTitle,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.style28Bold,
                ),
                const SizedBox(height: 15),
                Text(
                  context.translate.forgotPasswordSubtitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: AppTextStyles.style18Medium.copyWith(
                    color: AppColors.buttonDisabled,
                  ),
                ),
              ],
            ),
            Form(
              key: _emailFormKey,
              child: ForgotPasswordEmailSection(
                controller: _emailController,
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
              ),
            ),
            const Spacer(),
            PrimaryActionButton(
              label: context.translate.forgotPasswordRequestOtp,
              isEnabled: _isFormValid,
              onPressed: _onRequestOtpPressed,
              height: 55,
              borderRadius: 12,
            ),
            const SizedBox(height: 24),
            const ScreenHomeIndicator(),
          ],
        ),
      ),
    );
  }
}
