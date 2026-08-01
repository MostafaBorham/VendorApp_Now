import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:svg_flutter/svg.dart';

/// The round green send button on the end edge of the reply composer. The
/// asset bakes in its own 56px circle.
class ChatSendButton extends StatelessWidget {
  const ChatSendButton({
    super.key,
    required this.onTap,
    this.isSending = false,
    this.isEnabled = true,
  });

  static const double size = 56;

  final VoidCallback onTap;
  final bool isSending;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    if (isSending) {
      return const SizedBox(
        width: size,
        height: size,
        child: Padding(
          padding: EdgeInsets.all(16),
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
          radius: size / 2,
          child: Opacity(
            opacity: isEnabled ? 1 : 0.4,
            child: SvgPicture.asset(
              AppSvgIcons.sendMessageIcon,
              width: size,
              height: size,
            ),
          ),
        ),
      ),
    );
  }
}
