import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../widgets/verification_code_row.dart';
import '../widgets/verification_paste_code_chip.dart';
import '../widgets/verification_resend_section.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  static const int _codeLength = 5;

  String _email = '';
  bool _isPasswordResetFlow = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  final VendorAuthRepository _authRepository = VendorAuthRepository();
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  bool get _isCodeComplete =>
      _controllers.every((controller) => controller.text.trim().isNotEmpty);

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_codeLength, (_) => TextEditingController());
    _focusNodes = List.generate(_codeLength, (_) => FocusNode());

    for (final focusNode in _focusNodes) {
      focusNode.addListener(_onFocusChanged);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes.first.requestFocus();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        const <String, dynamic>{};
    _email = (args[AppKeys.authEmailKey] as String? ?? '').trim();
    _isPasswordResetFlow = args[AppKeys.passwordResetFlowKey] as bool? ?? false;
  }

  void _onFocusChanged() {
    setState(() {});
  }

  void _onCodeChanged(int index, String value) {
    if (value.isNotEmpty && index < _focusNodes.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    setState(() {
      _errorMessage = null;
    });
  }

  Future<void> _pasteCode() async {
    final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    final rawText = clipboardData?.text ?? '';
    final digits = rawText.replaceAll(RegExp(r'[^0-9]'), '');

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
    setState(() {});
  }

  Future<void> _onConfirmPressed() async {
    if (_isSubmitting || !_isCodeComplete) {
      return;
    }

    final code = _controllers
        .map((controller) => controller.text.trim())
        .join();

    if (_isPasswordResetFlow && _email.isNotEmpty) {
      Navigator.of(context).pushNamed(
        AppRoutes.createNewPasswordScreen,
        arguments: {
          AppKeys.authEmailKey: _email,
          AppKeys.authResetCodeKey: code,
          AppKeys.passwordResetFlowKey: true,
        },
      );
      return;
    }

    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.createNewPasswordScreen,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppAuthScaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 34, 18, 14),
        child: Column(
          children: [
            Text(
              context.translate.verificationTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.style28Bold,
            ),
            const SizedBox(height: 15),

            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: AppTextStyles.style16Medium.copyWith(
                  color: AppColors.buttonDisabled,
                ),
                children: [
                  TextSpan(
                    text: context.translate.verificationCodeSentTo(
                      _email.isEmpty ? 'vendor@example.com' : _email,
                    ),
                  ),
                  TextSpan(
                    text: context.translate.verificationChangeEmail,
                    style: AppTextStyles.style16Medium.copyWith(
                      color: AppColors.buttonGradientEnd,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.primary500Main,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () {
                        Navigator.pop(context);
                      },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            VerificationCodeRow(
              controllers: _controllers,
              focusNodes: _focusNodes,
              onCodeChanged: _onCodeChanged,
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: VerificationResendSection(
                onResendPressed: _onResendPressed,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: VerificationPasteCodeChip(onPressed: _pasteCode),
            ),
            const Spacer(),
            if (_errorMessage != null) ...[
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
              const SizedBox(height: 12),
            ],
            PrimaryActionButton(
              label: context.translate.commonConfirm,
              isEnabled: _isCodeComplete && !_isSubmitting,
              isLoading: _isSubmitting,
              onPressed: _onConfirmPressed,
              height: 55,
              borderRadius: 8,
            ),
            const SizedBox(height: 18),
            const ScreenHomeIndicator(),
          ],
        ),
      ),
    );
  }

  Future<void> _onResendPressed() async {
    if (!_isPasswordResetFlow || _email.isEmpty || _isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await _authRepository.requestPasswordResetOtp(email: _email);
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

  String _mapErrorMessage(VendorAuthException error) {
    return VendorAuthMessageMapper.verification(context.translate, error);
  }

  @override
  void dispose() {
    _authRepository.dispose();
    for (final controller in _controllers) {
      controller.dispose();
    }

    for (final focusNode in _focusNodes) {
      focusNode
        ..removeListener(_onFocusChanged)
        ..dispose();
    }

    super.dispose();
  }
}
