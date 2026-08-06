import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/controllers/auth_async_action_controller.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/coordinators/auth_flow_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/coordinators/auth_flow_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/routes/auth_route_args.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/support/vendor_auth_message_mapper.dart';

import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/widgets/screen_home_indicator.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/verification_code_row.dart';
import '../widgets/verification_header.dart';
import '../widgets/verification_paste_code_chip.dart';
import '../widgets/verification_resend_section.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key, this.args});

  final VerificationRouteArgs? args;

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  static const int _codeLength = 5;

  static const int _resendCooldownSeconds = 60;

  static final RegExp _singleDigit = RegExp(r'^[0-9]$');

  String _email = '';
  bool _isPasswordResetFlow = false;
  int _resendRemaining = 0;
  Timer? _resendTimer;
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;
  final AuthAsyncActionController _actionController =
      AuthAsyncActionController();
  final ValueNotifier<int> _resendRemainingNotifier = ValueNotifier(0);
  late final AuthFlowCoordinator _flowCoordinator;

  bool get _isCodeComplete => _controllers.every(
    (controller) => _singleDigit.hasMatch(controller.text.trim()),
  );

  @override
  void initState() {
    super.initState();
    _flowCoordinator = ref.read(authFlowCoordinatorProvider);
    _controllers = List.generate(_codeLength, (_) => TextEditingController());
    _focusNodes = List.generate(_codeLength, (_) => FocusNode());

    _startResendCooldown();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes.first.requestFocus();
      }
    });
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    _resendRemaining = _resendCooldownSeconds;
    _resendRemainingNotifier.value = _resendCooldownSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendRemaining <= 1) {
        timer.cancel();
        _resendRemaining = 0;
        _resendRemainingNotifier.value = 0;
      } else {
        _resendRemaining--;
        _resendRemainingNotifier.value = _resendRemaining;
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = widget.args;
    _email = args?.email.trim() ?? '';
    _isPasswordResetFlow = args?.isPasswordResetFlow ?? false;
  }

  void _onCodeChanged(int index, String value) {
    if (value.isNotEmpty && index < _focusNodes.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    _actionController.clearError();
  }

  Future<void> _pasteCode() async {
    String digits;
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      final rawText = clipboardData?.text ?? '';
      digits = rawText.replaceAll(RegExp(r'[^0-9]'), '');
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }

    if (digits.isEmpty) {
      return;
    }

    for (var index = 0; index < _controllers.length; index++) {
      _controllers[index].text = index < digits.length ? digits[index] : '';
    }

    final nextIndex = digits.length >= _codeLength
        ? _codeLength - 1
        : digits.length;
    _focusNodes[nextIndex].requestFocus();
    _actionController.clearError();
  }

  Future<void> _onConfirmPressed() async {
    if (_actionController.isSubmitting || !_isCodeComplete) {
      return;
    }

    final code = _controllers
        .map((controller) => controller.text.trim())
        .join();
    if (!_isPasswordResetFlow || _email.isEmpty) {
      await _flowCoordinator.openForgotPassword(context);
      return;
    }

    await _actionController.runWithData<String>(
      action: () => ref
          .read(verifyPasswordResetOtpUseCaseProvider)
          .call(email: EmailAddress.parse(_email), code: code),
      isMounted: () => mounted,
      mapError: _mapErrorMessage,
      onSuccess: (resetToken) => _flowCoordinator.openCreateNewPassword(
        context,
        args: CreateNewPasswordRouteArgs(
          email: _email,
          resetToken: resetToken,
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 34, 18, 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        VerificationHeader(
                          email: _email,
                          onChangeEmail: () =>
                              _flowCoordinator.returnToForgotPassword(context),
                        ),
                        const SizedBox(height: 22),
                        AnimatedBuilder(
                          animation: Listenable.merge([
                            ..._controllers,
                            ..._focusNodes,
                          ]),
                          builder: (context, _) {
                            return VerificationCodeRow(
                              controllers: _controllers,
                              focusNodes: _focusNodes,
                              onCodeChanged: _onCodeChanged,
                            );
                          },
                        ),
                        Gap(10),

                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Column(
                            mainAxisSize: .min,
                            crossAxisAlignment: .start,
                            children: [
                              ValueListenableBuilder<int>(
                                valueListenable: _resendRemainingNotifier,
                                builder: (context, resendRemaining, _) {
                                  return VerificationResendSection(
                                    onResendPressed: _onResendPressed,
                                    remainingSeconds: resendRemaining,
                                  );
                                },
                              ),
                              Gap(10),
                              VerificationPasteCodeChip(onPressed: _pasteCode),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: AnimatedBuilder(
                        animation: Listenable.merge([
                          ..._controllers,
                          _actionController.isSubmittingNotifier,
                          _actionController.errorMessageNotifier,
                        ]),
                        builder: (context, _) {
                          final isSubmitting =
                              _actionController.isSubmittingNotifier.value;
                          final errorMessage =
                              _actionController.errorMessageNotifier.value;

                          return Column(
                            children: [
                              if (errorMessage != null) ...[
                                AuthErrorBanner(message: errorMessage),
                                const SizedBox(height: 12),
                              ],
                              PrimaryActionButton(
                                label: context.translate.commonConfirm,
                                isEnabled: _isCodeComplete && !isSubmitting,
                                isLoading: isSubmitting,
                                onPressed: _onConfirmPressed,
                                height: 55,
                                borderRadius: 8,
                              ),
                              const SizedBox(height: 18),
                              const ScreenHomeIndicator(),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _onResendPressed() async {
    if (!_isPasswordResetFlow ||
        _email.isEmpty ||
        _actionController.isSubmitting ||
        _resendRemaining > 0) {
      return;
    }

    await _actionController.run(
      action: () => ref
          .read(requestPasswordResetOtpUseCaseProvider)
          .call(email: EmailAddress.parse(_email)),
      isMounted: () => mounted,
      mapError: _mapErrorMessage,
      onSuccess: _startResendCooldown,
    );
  }

  String _mapErrorMessage(Object error) {
    return VendorAuthMessageMapper.verification(context.translate, error);
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _actionController.dispose();
    _resendRemainingNotifier.dispose();
    for (final controller in _controllers) {
      controller.dispose();
    }

    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }

    super.dispose();
  }
}
