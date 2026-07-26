import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:svg_flutter/svg.dart';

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
    final tooltip = context.translate.supportTicketsAttachButtonTooltip;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: !isLoading,
        label: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkResponse(
            onTap: isLoading ? null : onTap,
            radius: 24,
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
          ),
        ),
      ),
    );
  }
}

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

    final tooltip = context.translate.supportTicketsSendButtonTooltip;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: isEnabled,
        label: tooltip,
        child: InkResponse(
          onTap: isEnabled ? onTap : null,
          radius: 24,
          child: Opacity(
            opacity: isEnabled ? 1 : 0.4,
            child: SvgPicture.asset(AppSvgIcons.sendMessageIcon),
          ),
        ),
      ),
    );
  }
}
