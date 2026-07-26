import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.onValidate,
    this.autofillHints,
    this.autocorrect = true,
    this.enableSuggestions = true,
  });

  final String label;
  final TextEditingController controller;
  final String hintText;
  final Widget prefixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;

  final FormFieldValidator<String>? onValidate;

  /// Lets a password manager recognize/save/fill this field (e.g.
  /// `[AutofillHints.email]`, `[AutofillHints.password]`). Null by default —
  /// unchanged behaviour for any caller that doesn't pass it.
  final Iterable<String>? autofillHints;

  /// Password fields should pass `false` for both this and
  /// [enableSuggestions] — some Android IMEs otherwise still surface a
  /// word-suggestion bar for an obscured field, risking partial password
  /// content being cached by the keyboard's own suggestion engine.
  final bool autocorrect;
  final bool enableSuggestions;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.black,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            validator: onValidate,
            autovalidateMode: AutovalidateMode.disabled,
            onTapOutside: (event) => FocusScope.of(context).unfocus(),
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            autofillHints: autofillHints,
            autocorrect: autocorrect,
            enableSuggestions: enableSuggestions,
            decoration: InputDecoration(
              hintText: hintText,
              contentPadding: EdgeInsets.all(10),
              hintStyle: const TextStyle(
                color: AppColors.neutral300,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 8.0),
                child: prefixIcon,
              ),
              prefixIconConstraints: BoxConstraints(
                maxWidth: 50,
                minHeight: 25,
                minWidth: 25,
                maxHeight: 50,
              ),
              suffixIcon: suffixIcon,
              fillColor: AppColors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.neutral400),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppColors.primaryGreen,
                  width: 1.2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppColors.error,
                  width: 1.2,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: AppColors.error,
                  width: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
