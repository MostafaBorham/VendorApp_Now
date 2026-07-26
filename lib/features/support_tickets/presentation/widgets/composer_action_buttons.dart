import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:svg_flutter/svg.dart';

/// Paperclip button that opens the gallery/camera/document source picker —
/// shows a spinner instead of the paperclip while a pick is being read into
/// memory.
class ChatAttachButton extends StatelessWidget {
  const ChatAttachButton({
    super.key,
    required this.onTap,
    this.isLoading = false,
  });

  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.neutral200),
        ),
        child: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.neutral600,
                  ),
                ),
              )
            : const Icon(
                Icons.attach_file,
                size: 20,
                color: AppColors.neutral600,
              ),
      ),
    );
  }
}

/// Green gradient circle with a send glyph (placeholder icon) — swapped for
/// a spinner while a request is outstanding, and greyed out both while
/// sending (preventing a double-submit / duplicate ticket) and while the
/// text field is empty (sending has always required text; this just makes
/// that visible instead of a silent no-op tap).
class ChatSendButton extends StatelessWidget {
  const ChatSendButton({
    super.key,
    required this.onTap,
    this.isSending = false,
    this.isEnabled = true,
  });

  final VoidCallback onTap;
  final bool isSending;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    if (isSending) {
      return const SizedBox(
        width: 44,
        height: 44,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary500Main),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Opacity(
        opacity: isEnabled ? 1 : 0.4,
        child: SvgPicture.asset(AppSvgIcons.sendMessageIcon),
      ),
    );
  }
}
