import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import 'chat_message_bubble.dart';
import '../controllers/ticket_chat_provider.dart';

/// Section: the scrollable conversation.
///
/// Reversed so the newest message sits at the bottom and stays in view as new
/// messages are sent. Watches [ticketChatProvider] for live updates.
class ChatMessageList extends ConsumerWidget {
  const ChatMessageList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(
      ticketChatProvider.select((state) => state.messages),
    );

    return ListView.separated(
      reverse: true,
      padding: const EdgeInsets.all(18),
      itemCount: messages.length,
      separatorBuilder: (_, _) => const Gap(12),
      itemBuilder: (_, index) {
        // Map the reversed index back to chronological order.
        final message = messages[messages.length - 1 - index];
        return ChatMessageBubble(message: message);
      },
    );
  }
}
