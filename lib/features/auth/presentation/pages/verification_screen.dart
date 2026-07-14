import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nowdelivery_vendor_app/core/constants/app_keys.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/support/vendor_auth_message_mapper.dart';

import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/widgets/screen_home_indicator.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/verification_code_row.dart';
import '../widgets/verification_header.dart';
import '../widgets/verification_paste_code_chip.dart';
import '../widgets/verification_resend_section.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  static const int _codeLength = 5;

  /// Matches the backend `otp.resend_after` cooldown (seconds) before a new
  /// code may be requested.
  static const int _resendCooldownSeconds = 60;

  static final RegExp _singleDigit = RegExp(r'^[0-9]$');

  String _email = '';
  bool _isPasswordResetFlow = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  int _resendRemaining = 0;
  Timer? _resendTimer;
  final VendorAuthRepository _authRepository = VendorAuthRepository();
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  /// Every box must hold exactly one digit — guards against whitespace or
  /// stray non-numeric input slipping through as "complete".
  bool get _isCodeComplete => _controllers.every(
    (controller) => _singleDigit.hasMatch(controller.text.trim()),
  );

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_codeLength, (_) => TextEditingController());
    _focusNodes = List.generate(_codeLength, (_) => FocusNode());

    for (final focusNode in _focusNodes) {
      focusNode.addListener(_onFocusChanged);
    }

    // A code was just dispatched before this screen opened, so start the
    // resend cooldown immediately.
    _startResendCooldown();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNodes.first.requestFocus();
      }
    });
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendRemaining = _resendCooldownSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendRemaining <= 1) {
        timer.cancel();
        setState(() => _resendRemaining = 0);
      } else {
        setState(() => _resendRemaining--);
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
    setState(() {
      _errorMessage = null;
    });
  }

  Future<void> _onConfirmPressed() async {
    if (_isSubmitting || !_isCodeComplete) {
      return;
    }

    final code = _controllers
        .map((controller) => controller.text.trim())
        .join();

    // Without a reset flow there is no code to verify against the backend;
    // preserve the legacy navigation for that (currently unused) path.
    if (!_isPasswordResetFlow || _email.isEmpty) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.createNewPasswordScreen,
        (route) => false,
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      // Exchange the OTP for a single-use reset token; the reset endpoint
      // requires the token, not the raw code.
      final resetToken = await _authRepository.verifyPasswordResetOtp(
        email: _email,
        code: code,
      );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pushNamed(
        AppRoutes.createNewPasswordScreen,
        arguments: {
          AppKeys.authEmailKey: _email,
          AppKeys.authResetTokenKey: resetToken,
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
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = _mapErrorMessage(VendorAuthException.server());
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
        padding: const EdgeInsets.fromLTRB(18, 34, 18, 14),
        child: Column(
          children: [
            VerificationHeader(
              email: _email,
              onChangeEmail: () => Navigator.pop(context),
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
                remainingSeconds: _resendRemaining,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: VerificationPasteCodeChip(onPressed: _pasteCode),
            ),
            const Spacer(),
            if (_errorMessage != null) ...[
              AuthErrorBanner(message: _errorMessage),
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
    if (!_isPasswordResetFlow ||
        _email.isEmpty ||
        _isSubmitting ||
        _resendRemaining > 0) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await _authRepository.requestPasswordResetOtp(email: _email);

      if (!mounted) {
        return;
      }

      _startResendCooldown();
    } on VendorAuthException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = _mapErrorMessage(error);
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = _mapErrorMessage(VendorAuthException.server());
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
    _resendTimer?.cancel();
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
