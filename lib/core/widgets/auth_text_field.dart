import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AuthTextField extends StatefulWidget {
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
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  /// Design height of the bordered box: 12 padding + 21 line + 12 padding.
  static const double _fieldHeight = 45;

  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: const TextStyle(
              color: AppColors.neutral1200,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: Listenable.merge([_focusNode, widget.controller]),
            builder: (context, _) => _buildField(),
          ),
        ],
      ),
    );
  }

  Widget _buildField() {
    // The design darkens the border and the leading icon once the field is in
    // use — focused, or already filled in.
    final isActive = _focusNode.hasFocus || widget.controller.text.isNotEmpty;
    final suffixIcon = widget.suffixIcon;

    return TextFormField(
      focusNode: _focusNode,
      validator: widget.onValidate,
      autovalidateMode: AutovalidateMode.disabled,
      onTapOutside: (event) => _focusNode.unfocus(),
      controller: widget.controller,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      autofillHints: widget.autofillHints,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      style: const TextStyle(
        color: AppColors.neutral1200,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: const TextStyle(
          color: AppColors.neutral300,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        isDense: true,
        contentPadding: EdgeInsetsDirectional.only(
          top: 12,
          bottom: 12,
          // The suffix box already carries the 12px edge inset when present.
          end: suffixIcon == null ? 12 : 0,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
          child: isActive
              ? ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    AppColors.neutral1000,
                    BlendMode.srcIn,
                  ),
                  child: widget.prefixIcon,
                )
              : widget.prefixIcon,
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        // Sized so the toggle keeps a full-height tap target without pushing
        // the box past its 45px design height.
        suffixIcon: suffixIcon == null
            ? null
            : SizedBox(width: 44, height: _fieldHeight, child: suffixIcon),
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        enabledBorder: _border(
          isActive ? AppColors.neutral1000 : AppColors.neutral400,
        ),
        focusedBorder: _border(AppColors.neutral1000),
        errorBorder: _border(AppColors.error, width: 1.2),
        focusedErrorBorder: _border(AppColors.error, width: 1.2),
      ),
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
