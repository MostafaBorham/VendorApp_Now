import 'support_ticket_attachment.dart';

/// Who sent a chat message.
enum ChatSender {
  /// The vendor (the current user) — green bubble on the left.
  me,

  /// The support agent — bordered white bubble on the right with an avatar.
  support,
}

/// A single message in a support-ticket conversation.
class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.sender,
    this.attachments = const [],
  });

  final String text;
  final ChatSender sender;

  /// Only ever populated on the opening (description) message — the backend
  /// only accepts attachments when a ticket is first created, never on a
  /// reply, so no other bubble can carry one.
  final List<SupportTicketAttachment> attachments;
}
