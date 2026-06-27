import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nowdelivery_vendor_app/core/constants/app_keys.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_auth_scaffold.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/widgets/screen_home_indicator.dart';
import '../widgets/verification_code_row.dart';
import '../widgets/verification_paste_code_chip.dart';
import '../widgets/verification_resend_section.dart';
import 'create_new_password_screen.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  static const int _codeLength = 5;

  late final bool verifyLogin;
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
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    verifyLogin = args[AppKeys.verifyLoginKey];
  }

  @override
  void dispose() {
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

  void _onFocusChanged() {
    setState(() {});
  }

  void _onCodeChanged(int index, String value) {
    if (value.isNotEmpty && index < _focusNodes.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    setState(() {});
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

  void _onConfirmPressed() {
    if (!verifyLogin) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const CreateNewPasswordScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppAuthScaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 34, 18, 14),
        child: Column(
          children: [
            Text(
              'Verification Code',
              textAlign: TextAlign.center,
              style: AppTextStyles.style28Bold,
            ),
            const SizedBox(height: 15),
            /*Row(
            spacing: 5,
            children: [
              Text('A 5-Digit Code Has Been Sent To Your Email\n'
                  '(Ahmed.Hossam@Now-Delivery.Com),',style: AppTextStyles.style16Medium.copyWith(
                color: AppColors.buttonDisabled,
              )),
              Text('Change\nYour Email',style: AppTextStyles.style16Medium.copyWith(
                color: AppColors.buttonGradientEnd,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.success,
              )),
            ],
          ),*/
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: AppTextStyles.style16Medium.copyWith(
                  color: AppColors.buttonDisabled,
                ),
                children: [
                  TextSpan(
                    text:
                        'A 5-Digit Code Has Been Sent To Your Email\n'
                        '(Ahmed.Hossam@Now-Delivery.Com), ',
                  ),
                  TextSpan(
                    text: 'Change\nYour Email',
                    style: AppTextStyles.style16Medium.copyWith(
                      color: AppColors.buttonGradientEnd,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.success,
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
              child: VerificationResendSection(onResendPressed: () {}),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: VerificationPasteCodeChip(onPressed: _pasteCode),
            ),
            const Spacer(),
            PrimaryActionButton(
              label: 'Confirm',
              isEnabled: _isCodeComplete,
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
}
