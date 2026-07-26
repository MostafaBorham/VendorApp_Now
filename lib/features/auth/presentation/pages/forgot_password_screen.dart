import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/constants/app_keys.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';
import 'package:nowdelivery_vendor_app/core/validation/email_validator.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/support/vendor_auth_message_mapper.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/forgot_password_email_section.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final ValueNotifier<bool> _isSubmittingNotifier = ValueNotifier(false);
  final ValueNotifier<String?> _errorMessageNotifier = ValueNotifier(null);

  bool get _isFormValid => _emailController.text.trim().isNotEmpty;
  final _emailFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_clearErrorMessage);
  }

  void _clearErrorMessage() {
    if (_errorMessageNotifier.value != null) {
      _errorMessageNotifier.value = null;
    }
  }

  Future<void> _onRequestOtpPressed() async {
    FocusScope.of(context).unfocus();

    if (!(_emailFormKey.currentState?.validate() ?? false) ||
        _isSubmittingNotifier.value) {
      return;
    }

    _isSubmittingNotifier.value = true;
    _errorMessageNotifier.value = null;

    try {
      final result = await ref
          .read(requestPasswordResetOtpUseCaseProvider)
          .call(email: EmailAddress.parse(_emailController.text.trim()));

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

      Navigator.of(context).pushNamed(
        AppRoutes.verificationScreen,
        arguments: {
          AppKeys.authEmailKey: _emailController.text.trim(),
          AppKeys.passwordResetFlowKey: true,
        },
      );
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
                  _emailController,
                  _isSubmittingNotifier,
                  _errorMessageNotifier,
                ]),
                builder: (context, _) {
                  final isSubmitting = _isSubmittingNotifier.value;
                  final errorMessage = _errorMessageNotifier.value;

                  return Padding(
                    padding: const EdgeInsets.only(
                      top: 48,
                      right: 20,
                      left: 20,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            const SizedBox(height: 20),
                            Form(
                              key: _emailFormKey,
                              child: ForgotPasswordEmailSection(
                                controller: _emailController,
                                onValidate: (value) {
                                  if (value == null || value.isEmpty) {
                                    return context
                                        .translate
                                        .commonEmailRequired;
                                  } else if (!isValidEmail(value)) {
                                    return context.translate.commonInvalidEmail;
                                  }

                                  return null;
                                },
                              ),
                            ),
                            AuthErrorBanner(message: errorMessage),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Column(
                            children: [
                              PrimaryActionButton(
                                label:
                                    context.translate.forgotPasswordRequestOtp,
                                isEnabled: _isFormValid && !isSubmitting,
                                isLoading: isSubmitting,
                                onPressed: _onRequestOtpPressed,
                                height: 55,
                                borderRadius: 12,
                              ),
                              const SizedBox(height: 50),
                            ],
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
    return VendorAuthMessageMapper.forgotPassword(context.translate, error);
  }

  @override
  void dispose() {
    _emailController
      ..removeListener(_clearErrorMessage)
      ..dispose();
    _isSubmittingNotifier.dispose();
    _errorMessageNotifier.dispose();
    super.dispose();
  }
}
