import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import 'attachment_preview.dart';
import 'ticket_chat_provider.dart';

/// A bubble never spans the full screen width — leaving this fraction clear
/// keeps a short message from looking like a wall of text and, more
/// importantly, keeps the support avatar readable next to it.
const double _maxBubbleWidthFraction = 0.72;

/// A single chat bubble.
///
///  - [ChatSender.me] → green bubble aligned to the left, no avatar.
///  - [ChatSender.support] → bordered white bubble aligned to the right with a
///    support avatar beside it.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final bool isMe = message.sender == ChatSender.me;
    final double maxWidth =
        MediaQuery.of(context).size.width * _maxBubbleWidthFraction;

    final Widget bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isMe ? AppColors.primary500Main : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: isMe ? null : Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message.text.isNotEmpty)
            CommonText(
              message.text,
              fontSize: 13,
              weight: FontWeight.w500,
              color: isMe ? AppColors.white : AppColors.neutral1000,
            ),
          for (final attachment in message.attachments) ...[
            if (message.text.isNotEmpty ||
                attachment != message.attachments.first)
              const Gap(8),
            AttachmentPreview(attachment: attachment, isMe: isMe),
          ],
        ],
      ),
    );

    if (isMe) {
      return Align(alignment: Alignment.centerLeft, child: bubble);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(child: bubble),
        const Gap(8),
        const _SupportAvatar(),
      ],
    );
  }
}

/// Pale green avatar placeholder with an online dot — not redesigned.
class _SupportAvatar extends StatelessWidget {
  const _SupportAvatar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SvgPicture.asset(AppSvgIcons.personIcon),
          Positioned(
            right: 0,
            bottom: 0,
            child: SvgPicture.asset(AppSvgIcons.onlineIndicatorIcon),
          ),
        ],
      ),
    );
  }
}
