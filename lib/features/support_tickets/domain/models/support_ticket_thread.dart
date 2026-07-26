import 'package:nowdelivery_vendor_app/core/value_objects.dart';

import '../utils/support_ticket_text.dart';
import 'chat_message.dart';
import 'support_ticket.dart';
import 'support_ticket_attachment.dart';
import 'support_ticket_category.dart';
import 'support_ticket_reply.dart';

class SupportTicketThread {
  const SupportTicketThread({
    required this.id,
    required this.number,
    required this.description,
    required this.status,
    required this.category,
    required this.repliesCount,
    this.attachments = const [],
    this.replies = const [],
  });

  final int id;
  final String number;
  final String description;
  final SupportTicketStatus status;
  final SupportTicketCategory category;
  final int repliesCount;
  final List<SupportTicketAttachment> attachments;
  final List<SupportTicketReply> replies;

  TicketId get ticketId => TicketId.parse(id);

  List<ChatMessage> get conversationMessages {
    final messages = <ChatMessage>[];
    final descriptionText = sanitizeDescriptionText(description);

    if (descriptionText.isNotEmpty || attachments.isNotEmpty) {
      messages.add(
        ChatMessage(
          text: descriptionText,
          sender: ChatSender.me,
          attachments: attachments,
        ),
      );
    }

    for (final reply in replies.reversed) {
      messages.add(ChatMessage(text: reply.body.trim(), sender: reply.sender));
    }

    return messages
        .where(
          (message) =>
              message.text.trim().isNotEmpty || message.attachments.isNotEmpty,
        )
        .toList();
  }
}
