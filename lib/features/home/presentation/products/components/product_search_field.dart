import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:svg_flutter/svg.dart';

/// Section: the search bar used to filter the products list.
///
/// While the field holds focus a leading back button slides in and a clear
/// (reset) icon appears inside the field:
///  - the clear icon empties the typed text but keeps the field focused.
///  - the back button drops focus and asks the parent to restore the default
///    products via [onBack].
class ProductSearchField extends StatefulWidget {
  const ProductSearchField({
    super.key,
    this.controller,
    this.onChanged,
    this.onBack,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// Invoked when the leading back button is tapped, after focus is dropped.
  final VoidCallback? onBack;

  @override
  State<ProductSearchField> createState() => _ProductSearchFieldState();
}

class _ProductSearchFieldState extends State<ProductSearchField> {
  final FocusNode _focusNode = FocusNode();

  static const Duration _animationDuration = Duration(milliseconds: 200);
  static const double _fieldHeight = 50;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _onFocusChanged() => setState(() {});

  /// Clears the typed text and notifies the parent, keeping focus so the user
  /// can keep searching.
  void _clear() {
    widget.controller?.clear();
    widget.onChanged?.call('');
  }

  /// Drops focus (closing the keyboard) and hands control back to the parent
  /// so the default products can be restored.
  void _back() {
    _focusNode.unfocus();
    widget.onBack?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Leading back button — only present while the field is focused.
        AnimatedSize(
          duration: _animationDuration,
          curve: Curves.easeInOut,
          alignment: Alignment.centerLeft,
          child: _focusNode.hasFocus
              ? Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: _BackButton(onTap: _back),
                )
              // Keeps the row height stable while the button is hidden.
              : const SizedBox(height: _fieldHeight),
        ),
        Expanded(child: _buildField()),
      ],
    );
  }

  Widget _buildField() {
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
        // In-field reset (clear) control — shown while focused.
        suffixIcon: _focusNode.hasFocus
            ? GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _clear,
                child: const Padding(
                  padding: EdgeInsetsDirectional.only(start: 12, end: 14),
                  child: Icon(
                    Icons.highlight_off,
                    size: 22,
                    color: AppColors.neutral500,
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

/// The square back button shown beside the search field while it is focused.
/// The border and glyph are baked into the placeholder SVG, so it is rendered
/// as-is — not redesigned.
class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SvgPicture.asset(
        AppSvgIcons.inputBackIcon,
        width: 48,
        height: 50,
      ),
    );
  }
}
