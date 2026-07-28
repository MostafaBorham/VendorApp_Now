import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';
import 'package:nowdelivery_vendor_app/core/validation/email_validator.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/controllers/auth_async_action_controller.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/coordinators/auth_flow_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/routes/auth_route_args.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/support/vendor_auth_message_mapper.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/forgot_password_email_section.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.flowCoordinator});

  final AuthFlowCoordinator? flowCoordinator;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final AuthAsyncActionController _actionController =
      AuthAsyncActionController();
  late final AuthFlowCoordinator _flowCoordinator;

  bool get _isFormValid => _emailController.text.trim().isNotEmpty;
  final _emailFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _flowCoordinator =
        widget.flowCoordinator ??
        const AuthFlowCoordinator(navigator: AppNavigator());
    _emailController.addListener(_actionController.clearError);
  }

  Future<void> _onRequestOtpPressed() async {
    FocusScope.of(context).unfocus();

    if (!(_emailFormKey.currentState?.validate() ?? false) ||
        _actionController.isSubmitting) {
      return;
    }

    await _actionController.run(
      action: () => ref
          .read(requestPasswordResetOtpUseCaseProvider)
          .call(email: EmailAddress.parse(_emailController.text.trim())),
      isMounted: () => mounted,
      mapError: _mapErrorMessage,
      onSuccess: () => _flowCoordinator.openVerification(
        context,
        args: VerificationRouteArgs(
          email: _emailController.text.trim(),
          isPasswordResetFlow: true,
        ),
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
                  _emailController,
                  _actionController.isSubmittingNotifier,
                  _actionController.errorMessageNotifier,
                ]),
                builder: (context, _) {
                  final isSubmitting =
                      _actionController.isSubmittingNotifier.value;
                  final errorMessage =
                      _actionController.errorMessageNotifier.value;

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
                            Gap(10),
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
      ..removeListener(_actionController.clearError)
      ..dispose();
    _actionController.dispose();
    super.dispose();
  }
}
