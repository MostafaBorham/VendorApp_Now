import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

import 'attachment_preview.dart';
import '../controllers/ticket_chat_provider.dart';

/// A single chat bubble. Both kinds span the conversation's full width, as in
/// the design:
///
///  - [ChatSender.me] → green bubble, no avatar.
///  - [ChatSender.support] → bordered white bubble with the support avatar on
///    the end edge beside it.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final bool isMe = message.sender == ChatSender.me;

    final Widget bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: isMe ? AppColors.primary500Main : AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: isMe ? null : Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message.text.isNotEmpty)
            CommonText(
              message.text,
              fontSize: 14,
              weight: FontWeight.w500,
              color: isMe ? AppColors.neutral100 : AppColors.neutral1200,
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

    // Cap the bubble's width so it never spans the whole conversation, while
    // still letting short messages shrink to fit their text — but keep a
    // sensible minimum so tiny messages (e.g. a single dot) don't look cramped.
    final double parentWidth = MediaQuery.sizeOf(context).width;
    final double maxBubbleWidth = parentWidth * 0.75;
    final double minBubbleWidth = parentWidth * 0.20;

    if (isMe) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: minBubbleWidth,
            maxWidth: maxBubbleWidth,
          ),
          child: bubble,
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minBubbleWidth,
          maxWidth: maxBubbleWidth,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: bubble),
            const Gap(9),
            const _SupportAvatar(),
          ],
        ),
      ),
    );
  }
}

/// Pale green avatar with an online dot, on the conversation's end edge.
class _SupportAvatar extends StatelessWidget {
  const _SupportAvatar();

  static const double _size = 48;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: _size,
            height: _size,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primaryAlpha10,
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              AppSvgIcons.personIcon,
              width: 24,
              height: 24,
            ),
          ),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: SvgPicture.asset(
              AppSvgIcons.onlineIndicatorIcon,
              width: 16,
              height: 16,
            ),
          ),
        ],
      ),
    );
  }
}
