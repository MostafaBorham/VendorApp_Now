import 'package:flutter/material.dart';

import 'verification_code_box.dart';

class VerificationCodeRow extends StatelessWidget {
  const VerificationCodeRow({
    super.key,
    required this.controllers,
    required this.focusNodes,
    required this.onCodeChanged,
  });

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final void Function(int index, String value) onCodeChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        controllers.length,
        (index) => VerificationCodeBox(
          controller: controllers[index],
          focusNode: focusNodes[index],
          onChanged: (value) => onCodeChanged(index, value),
        ),
      ),
    );
  }
}
