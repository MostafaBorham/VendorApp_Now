import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';

class VerificationCodeBox extends StatelessWidget {
  const VerificationCodeBox({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isActive = focusNode.hasFocus || controller.text.isNotEmpty;

    return SizedBox(
      width: 60,
      height: 61,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.black,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
        ),
        maxLength: 1,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(1),
        ],
        decoration: InputDecoration(
          counterText: '',
          hintStyle: const TextStyle(
            color: AppColors.neutral300,
            fontSize: 24,
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: isActive ? AppColors.otpActiveFill : AppColors.white,
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(
              color: isActive ? AppColors.primary500Main : AppColors.neutral200,
              width: isActive ? 1.4 : 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: const BorderSide(
              color: AppColors.primary500Main,
              width: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}
