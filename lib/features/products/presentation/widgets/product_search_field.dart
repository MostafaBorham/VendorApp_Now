import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:svg_flutter/svg.dart';

class ProductSearchField extends StatefulWidget {
  const ProductSearchField({
    super.key,
    this.controller,
    this.onChanged,
    this.onBack,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  final VoidCallback? onBack;

  @override
  State<ProductSearchField> createState() => _ProductSearchFieldState();
}

class _ProductSearchFieldState extends State<ProductSearchField> {
  final FocusNode _focusNode = FocusNode();

  static const Duration _animationDuration = Duration(milliseconds: 200);
  static const double _fieldHeight = 50;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _clear() {
    widget.controller?.clear();
    widget.onChanged?.call('');
  }

  void _back() {
    _focusNode.unfocus();
    widget.onBack?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _focusNode,
      builder: (context, _) {
        return Row(
          children: [
            AnimatedSize(
              duration: _animationDuration,
              curve: Curves.easeInOut,
              alignment: Alignment.centerLeft,
              child: _focusNode.hasFocus
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: _BackButton(onTap: _back),
                    )
                  : const SizedBox(height: _fieldHeight),
            ),
            Expanded(child: _buildField(context)),
          ],
        );
      },
    );
  }

  Widget _buildField(BuildContext context) {
    final clearTooltip = MaterialLocalizations.of(context).clearButtonTooltip;

    return TextField(
      focusNode: _focusNode,
      controller: widget.controller,
      onChanged: widget.onChanged,
      onTapOutside: (_) => _focusNode.unfocus(),
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.neutral1200,
      ),
      decoration: InputDecoration(
        hintText: context.translate.productsSearchHint,
        hintStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.neutral400,
        ),
        isDense: true,
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        // Placeholder icon only — left untouched per design spec.
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
          child: SvgPicture.asset(
            AppSvgIcons.filterIcon,
            width: 18,
            height: 18,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: _focusNode.hasFocus
            ? Tooltip(
                message: clearTooltip,
                child: Semantics(
                  button: true,
                  label: clearTooltip,
                  child: InkResponse(
                    onTap: _clear,
                    radius: 18,
                    child: const Padding(
                      padding: EdgeInsetsDirectional.only(start: 12, end: 14),
                      child: Icon(
                        Icons.highlight_off,
                        size: 22,
                        color: AppColors.neutral500,
                      ),
                    ),
                  ),
                ),
              )
            : null,
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.neutral200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primaryGreen,
            width: 1.2,
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final backTooltip = MaterialLocalizations.of(context).backButtonTooltip;

    return Tooltip(
      message: backTooltip,
      child: Semantics(
        button: true,
        label: backTooltip,
        child: InkResponse(
          onTap: onTap,
          radius: 28,
          child: SvgPicture.asset(
            AppSvgIcons.inputBackIcon,
            width: 48,
            height: 50,
          ),
        ),
      ),
    );
  }
}
