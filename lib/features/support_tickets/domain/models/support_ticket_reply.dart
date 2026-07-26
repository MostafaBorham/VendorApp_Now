import 'chat_message.dart';

class SupportTicketReply {
  const SupportTicketReply({
    required this.body,
    required this.sender,
  });

  final String body;
  final ChatSender sender;
}
