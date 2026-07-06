import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/constants/app_keys.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/support/vendor_auth_message_mapper.dart';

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
  final VendorAuthRepository _authRepository = VendorAuthRepository();

  bool get _isFormValid => _emailFormKey.currentState?.validate() ?? false;
  final _emailFormKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onFormChanged);
  }

  void _onFormChanged() {
    if (!mounted) {
      return;
    }

    setState(() {
      _errorMessage = null;
    });
  }

  Future<void> _onRequestOtpPressed() async {
    FocusScope.of(context).unfocus();

    if (!(_emailFormKey.currentState?.validate() ?? false) || _isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await _authRepository.requestPasswordResetOtp(
        email: _emailController.text.trim(),
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushNamed(
        AppRoutes.verificationScreen,
        arguments: {
          AppKeys.authEmailKey: _emailController.text.trim(),
          AppKeys.passwordResetFlowKey: true,
        },
      );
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
            if (_errorMessage != null)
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
            const Spacer(),
            PrimaryActionButton(
              label: context.translate.forgotPasswordRequestOtp,
              isEnabled: _isFormValid && !_isSubmitting,
              isLoading: _isSubmitting,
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

  String _mapErrorMessage(VendorAuthException error) {
    return VendorAuthMessageMapper.forgotPassword(context.translate, error);
  }

  @override
  void dispose() {
    _authRepository.dispose();
    _emailController
      ..removeListener(_onFormChanged)
      ..dispose();
    super.dispose();
  }
}
