import 'package:flutter/material.dart';

import '../../../../core/widgets/auth_text_field.dart';

class ForgotPasswordEmailSection extends StatelessWidget {
  const ForgotPasswordEmailSection({
    super.key,
    required this.controller,
  });

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: 'Email address',
      controller: controller,
      hintText: 'Enter Your Email Address Here',
      keyboardType: TextInputType.emailAddress,
      prefixIcon: Icons.mark_email_unread_outlined,
    );
  }
}
