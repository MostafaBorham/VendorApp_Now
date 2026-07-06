import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:svg_flutter/svg.dart';

import '../../../../core/widgets/auth_text_field.dart';

class ForgotPasswordEmailSection extends StatelessWidget {
  const ForgotPasswordEmailSection({
    super.key,
    required this.controller,
    this.onValidate,
  });

  final TextEditingController controller;

  final FormFieldValidator<String>? onValidate;

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      onValidate: onValidate,
      label: context.translate.commonEmailAddressLabel,
      controller: controller,
      hintText: context.translate.commonEnterEmailHint,
      keyboardType: TextInputType.emailAddress,
      prefixIcon: SvgPicture.asset(AppSvgIcons.emailIcon),
    );
  }
}
